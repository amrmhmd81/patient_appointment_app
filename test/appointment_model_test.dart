import 'package:flutter_test/flutter_test.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
void main() {
  group('Appointment', () {
    test('should create an appointment with required fields', () {
      final now = DateTime.now();
      final appointment = Appointment(
        id: 'test-id',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: now,
        status: AppointmentStatus.pending,
        createdAt: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
      );
      expect(appointment.id, 'test-id');
      expect(appointment.doctorId, 'doctor-id');
      expect(appointment.doctorName, 'Dr. Test');
      expect(appointment.startTime, now);
      expect(appointment.status, AppointmentStatus.pending);
      expect(appointment.createdAt, now);
      expect(appointment.patientPhone, '+201000000000');
      expect(appointment.patientId, 'patient-id');
      expect(appointment.patientName, 'Test Patient');
      expect(appointment.patientAge, 30);
      expect(appointment.notes, null);
    });
    test('should create an appointment with optional notes', () {
      final now = DateTime.now();
      final appointment = Appointment(
        id: 'test-id',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: now,
        status: AppointmentStatus.pending,
        createdAt: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
        notes: 'Test notes',
      );
      expect(appointment.notes, 'Test notes');
    });
    test('should create a new appointment using factory constructor', () {
      final now = DateTime.now();
      final appointment = Appointment.create(
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
      );
      expect(appointment.id.isNotEmpty, true);
      expect(appointment.doctorId, 'doctor-id');
      expect(appointment.doctorName, 'Dr. Test');
      expect(appointment.startTime, now);
      expect(appointment.status, AppointmentStatus.pending);
      expect(appointment.patientPhone, '+201000000000');
      expect(appointment.patientId, 'patient-id');
      expect(appointment.patientName, 'Test Patient');
      expect(appointment.patientAge, 30);
    });
    test('should convert to and from JSON', () {
      final now = DateTime.now();
      final appointment = Appointment(
        id: 'test-id',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: now,
        status: AppointmentStatus.pending,
        createdAt: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
        notes: 'Test notes',
      );
      final json = appointment.toJson();
      final fromJson = Appointment.fromJson(json);
      expect(fromJson.id, appointment.id);
      expect(fromJson.doctorId, appointment.doctorId);
      expect(fromJson.doctorName, appointment.doctorName);
      expect(fromJson.startTime.toIso8601String(), appointment.startTime.toIso8601String());
      expect(fromJson.status, appointment.status);
      expect(fromJson.createdAt.toIso8601String(), appointment.createdAt.toIso8601String());
      expect(fromJson.patientPhone, appointment.patientPhone);
      expect(fromJson.patientId, appointment.patientId);
      expect(fromJson.patientName, appointment.patientName);
      expect(fromJson.patientAge, appointment.patientAge);
      expect(fromJson.notes, appointment.notes);
    });
    test('should calculate end time correctly', () {
      final startTime = DateTime(2023, 1, 1, 10, 0);
      final appointment = Appointment(
        id: 'test-id',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: startTime,
        status: AppointmentStatus.pending,
        createdAt: DateTime.now(),
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
      );
      final endTime = appointment.endTime;
      expect(endTime, DateTime(2023, 1, 1, 10, 30));
    });
    test('should check if appointment is today correctly', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 10, 0);
      final tomorrow = today.add(const Duration(days: 1));
      final todayAppointment = Appointment(
        id: 'test-id',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: today,
        status: AppointmentStatus.pending,
        createdAt: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
      );
      final tomorrowAppointment = Appointment(
        id: 'test-id-2',
        doctorId: 'doctor-id',
        doctorName: 'Dr. Test',
        startTime: tomorrow,
        status: AppointmentStatus.pending,
        createdAt: now,
        patientPhone: '+201000000000',
        patientId: 'patient-id',
        patientName: 'Test Patient',
        patientAge: 30,
      );
      expect(todayAppointment.isToday, true);
      expect(tomorrowAppointment.isToday, false);
    });
  });
  group('AppointmentStatus', () {
    test('should have correct display names', () {
      expect(AppointmentStatus.pending.displayName, 'Pending');
      expect(AppointmentStatus.approved.displayName, 'Approved');
      expect(AppointmentStatus.declined.displayName, 'Declined');
      expect(AppointmentStatus.completed.displayName, 'Completed');
      expect(AppointmentStatus.canceled.displayName, 'Canceled');
    });
    test('should check if appointment can be rescheduled correctly', () {
      expect(AppointmentStatus.pending.canBeRescheduled, true);
      expect(AppointmentStatus.approved.canBeRescheduled, true);
      expect(AppointmentStatus.declined.canBeRescheduled, false);
      expect(AppointmentStatus.completed.canBeRescheduled, false);
      expect(AppointmentStatus.canceled.canBeRescheduled, false);
    });
    test('should check if appointment can be canceled correctly', () {
      expect(AppointmentStatus.pending.canBeCanceled, true);
      expect(AppointmentStatus.approved.canBeCanceled, true);
      expect(AppointmentStatus.declined.canBeCanceled, false);
      expect(AppointmentStatus.completed.canBeCanceled, false);
      expect(AppointmentStatus.canceled.canBeCanceled, false);
    });
    test('should check if appointment is active correctly', () {
      expect(AppointmentStatus.pending.isActive, true);
      expect(AppointmentStatus.approved.isActive, true);
      expect(AppointmentStatus.declined.isActive, false);
      expect(AppointmentStatus.completed.isActive, false);
      expect(AppointmentStatus.canceled.isActive, false);
    });
  });
}
