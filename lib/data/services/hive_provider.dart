import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/services/hive_service.dart';

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});
final hiveInitProvider = FutureProvider<void>((ref) async {
  final hiveService = ref.read(hiveServiceProvider);
  await hiveService.init();
});
final userPhoneProvider = Provider<String?>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.userPhone;
});
final isLoggedInProvider = Provider<bool>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.isLoggedIn;
});
final isAdminProvider = Provider<bool>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.isAdmin;
});
final allDoctorsProvider = Provider<List<Doctor>>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.getDoctors();
});
final doctorByIdProvider =
    FutureProvider.family<Doctor?, String>((ref, id) async {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.getDoctorById(id);
});
final currentDoctorProvider = Provider<Doctor?>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  final userPhone = hiveService.userPhone;
  if (userPhone == null) return null;
  final doctors = hiveService.getDoctors();
  try {
    return doctors.firstWhere(
      (doctor) => doctor.phone == userPhone,
    );
  } catch (e) {
    return doctors.isNotEmpty ? doctors.first : null;
  }
});
final allAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return hiveService.getAppointments();
});
final upcomingAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  final userPhone = hiveService.userPhone;
  final isAdmin = hiveService.isAdmin;
  final isLoggedIn = hiveService.isLoggedIn;
  final allAppointments = hiveService.getAppointments();
  final result = allAppointments.where((appointment) {
    final isUpcomingAndActive =
        appointment.isUpcoming && appointment.status.isActive;
    if (!isUpcomingAndActive) return false;
    if (isAdmin) return true;
    if (!isLoggedIn || userPhone == null) return true;
    return appointment.patientPhone == userPhone;
  }).toList();
  result.sort((a, b) => a.startTime.compareTo(b.startTime));
  return result;
});
final missedAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  final userPhone = hiveService.userPhone;
  final isAdmin = hiveService.isAdmin;
  final isLoggedIn = hiveService.isLoggedIn;
  final allAppointments = hiveService.getAppointments();
  final result = allAppointments.where((appointment) {
    final isMissed = appointment.isPast &&
        appointment.status != AppointmentStatus.completed &&
        appointment.status != AppointmentStatus.canceled;
    if (!isMissed) return false;
    if (isAdmin) return true;
    if (!isLoggedIn || userPhone == null) return true;
    return appointment.patientPhone == userPhone;
  }).toList();
  result.sort((a, b) => b.startTime.compareTo(a.startTime));
  return result;
});
final completedAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  final userPhone = hiveService.userPhone;
  final isAdmin = hiveService.isAdmin;
  final isLoggedIn = hiveService.isLoggedIn;
  final allAppointments = hiveService.getAppointments();
  final result = allAppointments.where((appointment) {
    if (appointment.status != AppointmentStatus.completed) return false;
    if (isAdmin) return true;
    if (!isLoggedIn || userPhone == null) return true;
    return appointment.patientPhone == userPhone;
  }).toList();
  result.sort((a, b) => b.startTime.compareTo(a.startTime));
  return result;
});
final appointmentStatsProvider = Provider<Map<String, int>>((ref) {
  final allAppointments = ref.watch(allAppointmentsProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  int pendingCount = 0;
  int todayCount = 0;
  int completedCount = 0;
  int canceledCount = 0;
  for (final appointment in allAppointments) {
    if (appointment.status == AppointmentStatus.pending) {
      pendingCount++;
    }
    final appointmentDate = DateTime(
      appointment.startTime.year,
      appointment.startTime.month,
      appointment.startTime.day,
    );
    if (appointmentDate.isAtSameMomentAs(today) &&
        appointment.status.isActive) {
      todayCount++;
    }
    if (appointment.status == AppointmentStatus.completed) {
      completedCount++;
    }
    if (appointment.status == AppointmentStatus.canceled ||
        appointment.status == AppointmentStatus.declined) {
      canceledCount++;
    }
  }
  return {
    'pending': pendingCount,
    'today': todayCount,
    'completed': completedCount,
    'canceled': canceledCount,
  };
});
final specialtiesProvider = Provider<List<String>>((ref) {
  final doctors = ref.watch(allDoctorsProvider);
  final specialties =
      doctors.map((doctor) => doctor.specialty).toSet().toList();
  specialties.sort();
  return specialties;
});
final searchDoctorsProvider =
    Provider.family<List<Doctor>, ({String query, String? specialty})>(
        (ref, params) {
  final doctors = ref.watch(allDoctorsProvider);
  final query = params.query.toLowerCase();
  final specialty = params.specialty;
  return doctors.where((doctor) {
    if (specialty != null && doctor.specialty != specialty) {
      return false;
    }
    if (query.isNotEmpty) {
      return doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query);
    }
    return true;
  }).toList();
});
final appointmentsByPatientNameProvider =
    Provider.family<List<Appointment>, String>((ref, patientName) {
  final allAppointments = ref.watch(allAppointmentsProvider);
  return allAppointments
      .where((appointment) => appointment.patientName == patientName)
      .toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
});
