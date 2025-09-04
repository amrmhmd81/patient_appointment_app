import 'package:patient_appointment_app/data/models/appointment.dart';
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();
  Future<void> init() async {
  }
  Future<void> scheduleAppointmentReminder(Appointment? appointment) async {
    if (appointment == null) return;
  }
  Future<void> cancelAppointmentReminder(Appointment? appointment) async {
    if (appointment == null) return;
  }
  Future<void> scheduleAllReminders() async {
  }
  Future<void> cancelAllReminders() async {
  }
  Future<void> showAppointmentBookedNotification(Appointment? appointment) async {
    if (appointment == null) return;
  }
  Future<void> showAppointmentStatusChangedNotification(Appointment? appointment) async {
    if (appointment == null) return;
  }
  Future<bool> requestPermissions() async {
    return false;
  }
  Future<List<dynamic>> getPendingNotifications() async {
    return [];
  }
  Future<void> clearAllNotifications() async {
  }
}
