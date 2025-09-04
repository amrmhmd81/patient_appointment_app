import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();
  Future<void> init() async {
  }
  Future<void> requestPermissions() async {
  }
  Future<void> scheduleAppointmentReminder(Appointment appointment) async {
    DateFormat('h:mm a').format(appointment.startTime);
  }
  Future<void> cancelAppointmentReminder(Appointment appointment) async {
  }
  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
  }
}
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
final notificationInitProvider = FutureProvider<void>((ref) async {
  final notificationService = ref.read(notificationServiceProvider);
  await notificationService.init();
  await notificationService.requestPermissions();
});
extension AppointmentNotificationExtension on Appointment {
  Future<void> scheduleNotification(Ref ref) async {
    if (status == AppointmentStatus.approved) {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.scheduleAppointmentReminder(this);
    }
  }
  Future<void> cancelNotification(Ref ref) async {
    if (status == AppointmentStatus.canceled || 
        status == AppointmentStatus.declined ||
        status == AppointmentStatus.completed) {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.cancelAppointmentReminder(this);
    }
  }
}
final appointmentNotificationProvider = Provider.family<Future<void>, Appointment>((ref, appointment) async {
  switch (appointment.status) {
    case AppointmentStatus.approved:
      await appointment.scheduleNotification(ref);
      break;
    case AppointmentStatus.canceled:
    case AppointmentStatus.declined:
    case AppointmentStatus.completed:
      await appointment.cancelNotification(ref);
      break;
    case AppointmentStatus.pending:
      break;
  }
});
