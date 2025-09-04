import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
class ValidationService {
  final Ref _ref;
  ValidationService(this._ref);
  bool isTimeSlotAvailable({
    required String doctorId,
    required DateTime startTime,
    String? excludeAppointmentId,
  }) {
    final appointments = _ref.read(allAppointmentsProvider);
    final conflictingAppointments = appointments.where((appointment) {
      if (excludeAppointmentId != null && appointment.id == excludeAppointmentId) {
        return false;
      }
      if (!appointment.status.isActive) {
        return false;
      }
      if (appointment.doctorId != doctorId) {
        return false;
      }
      final appointmentStart = appointment.startTime;
      final appointmentEnd = appointment.endTime;
      final bookingEnd = startTime.add(const Duration(minutes: 30));
      return (startTime.isAtSameMomentAs(appointmentStart) ||
          startTime.isAfter(appointmentStart) && startTime.isBefore(appointmentEnd) ||
          bookingEnd.isAfter(appointmentStart) && bookingEnd.isBefore(appointmentEnd) ||
          startTime.isBefore(appointmentStart) && bookingEnd.isAfter(appointmentEnd));
    }).toList();
    return conflictingAppointments.isEmpty;
  }
  bool isValidFutureDate(DateTime date) {
    final now = DateTime.now();
    return date.isAfter(now);
  }
  bool validateAppointmentData({
    required String doctorId,
    required DateTime startTime,
    required String patientPhone,
    String? excludeAppointmentId,
  }) {
    if (!isValidFutureDate(startTime)) {
      return false;
    }
    if (!isTimeSlotAvailable(doctorId: doctorId, startTime: startTime, excludeAppointmentId: excludeAppointmentId)) {
      return false;
    }
    final appointments = _ref.read(allAppointmentsProvider);
    final conflictingPatientAppointments = appointments.where((appointment) {
      if (excludeAppointmentId != null && appointment.id == excludeAppointmentId) {
        return false;
      }
      if (!appointment.status.isActive) {
        return false;
      }
      if (appointment.patientPhone != patientPhone) {
        return false;
      }
      final appointmentStart = appointment.startTime;
      final appointmentEnd = appointment.endTime;
      final bookingEnd = startTime.add(const Duration(minutes: 30));
      return (startTime.isAtSameMomentAs(appointmentStart) ||
          startTime.isAfter(appointmentStart) && startTime.isBefore(appointmentEnd) ||
          bookingEnd.isAfter(appointmentStart) && bookingEnd.isBefore(appointmentEnd) ||
          startTime.isBefore(appointmentStart) && bookingEnd.isAfter(appointmentEnd));
    }).toList();
    if (conflictingPatientAppointments.isNotEmpty) {
      return false;
    }
    return true;
  }
  List<String> getAvailableTimeSlots({
    required String doctorId,
    required DateTime date,
  }) {
    final doctor = _ref.read(doctorByIdProvider(doctorId)).valueOrNull;
    if (doctor == null) {
      return [];
    }
    final weekday = date.weekday;
          WorkDay? workDay;
      try {
        workDay = doctor.workDays.firstWhere(
          (wd) => wd.weekday == weekday,
        );
      } catch (e) {
        workDay = WorkDay(weekday: weekday, slots: []);
      }
    if (workDay.slots.isEmpty) {
      return [];
    }
    final allSlots = workDay.slots;
    final appointments = _ref.read(allAppointmentsProvider);
    final bookedSlots = appointments
        .where((appointment) {
          if (!appointment.status.isActive) {
            return false;
          }
          if (appointment.doctorId != doctorId) {
            return false;
          }
          final appointmentDate = DateTime(
            appointment.startTime.year,
            appointment.startTime.month,
            appointment.startTime.day,
          );
          final targetDate = DateTime(
            date.year,
            date.month,
            date.day,
          );
          return appointmentDate.isAtSameMomentAs(targetDate);
        })
        .map((appointment) => '${appointment.startTime.hour}:${appointment.startTime.minute.toString().padLeft(2, '0')}')
        .toList();
    final availableSlots = allSlots.where((slot) => !bookedSlots.contains(slot)).toList();
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return availableSlots.where((slot) {
        final parts = slot.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final slotTime = DateTime(
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        );
        return slotTime.isAfter(now.add(const Duration(minutes: 30)));
      }).toList();
    }
    return availableSlots;
  }
}
final validationServiceProvider = Provider<ValidationService>((ref) {
  return ValidationService(ref);
});
final isTimeSlotAvailableProvider = Provider.family<bool, ({String doctorId, DateTime startTime, String? excludeAppointmentId})>((ref, params) {
  final validationService = ref.read(validationServiceProvider);
  return validationService.isTimeSlotAvailable(
    doctorId: params.doctorId,
    startTime: params.startTime,
    excludeAppointmentId: params.excludeAppointmentId,
  );
});
final validateAppointmentDataProvider = Provider.family<bool, ({String doctorId, DateTime startTime, String patientPhone})>((ref, params) {
  final validationService = ref.read(validationServiceProvider);
  return validationService.validateAppointmentData(
    doctorId: params.doctorId,
    startTime: params.startTime,
    patientPhone: params.patientPhone,
  );
});
final availableTimeSlotsProvider = Provider.family<List<String>, ({String doctorId, DateTime date})>((ref, params) {
  final validationService = ref.read(validationServiceProvider);
  return validationService.getAvailableTimeSlots(
    doctorId: params.doctorId,
    date: params.date,
  );
});
