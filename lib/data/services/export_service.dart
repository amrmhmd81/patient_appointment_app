import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/services/hive_service.dart';
class ExportService {
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();
  final HiveService _hiveService = HiveService();
  Future<File> exportToJson() async {
    final data = _hiveService.exportData();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/appointments_backup.json');
    await file.writeAsString(jsonString);
    return file;
  }
  Future<File> exportToICS(Appointment appointment) async {
    final icsContent = _generateICSContent(appointment);
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'appointment_${appointment.id}.ics';
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(icsContent);
    return file;
  }
  Future<File> exportAllToICS() async {
    final appointments = _hiveService.getAppointments();
    final icsContent = _generateMultipleICSContent(appointments);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/all_appointments.ics');
    await file.writeAsString(icsContent);
    return file;
  }
  String _generateICSContent(Appointment appointment) {
    final startTime = appointment.startTime;
    final endTime = appointment.endTime;
    final startDate = _formatDateForICS(startTime);
    final endDate = _formatDateForICS(endTime);
    final createdDate = _formatDateForICS(appointment.createdAt);
         return '''BEGIN:VCALENDAR
VERSION:2.0
PRODID:-
CALSCALE:GREGORIAN
METHOD:PUBLISH
BEGIN:VEVENT
UID:${appointment.id}@patient-appointment-app.com
DTSTART:$startDate
DTEND:$endDate
DTSTAMP:$createdDate
SUMMARY:موعد طبي مع ${appointment.doctorName}
DESCRIPTION:موعد طبي مع ${appointment.doctorName}
STATUS:${_getICSStatus(appointment.status)}
LOCATION:العيادة الطبية
ORGANIZER;CN=${appointment.doctorName}:mailto:doctor@clinic.com
ATTENDEE;ROLE=REQ-PARTICIPANT;PARTSTAT=NEEDS-ACTION;CN=المريض:mailto:patient@example.com
END:VEVENT
END:VCALENDAR''';
  }
  String _generateMultipleICSContent(List<Appointment> appointments) {
    final events = appointments.map((appointment) {
      final startTime = appointment.startTime;
      final endTime = appointment.endTime;
      final startDate = _formatDateForICS(startTime);
      final endDate = _formatDateForICS(endTime);
      final createdDate = _formatDateForICS(appointment.createdAt);
             return '''BEGIN:VEVENT
UID:${appointment.id}@patient-appointment-app.com
DTSTART:$startDate
DTEND:$endDate
DTSTAMP:$createdDate
SUMMARY:موعد طبي مع ${appointment.doctorName}
DESCRIPTION:موعد طبي مع ${appointment.doctorName}
STATUS:${_getICSStatus(appointment.status)}
LOCATION:العيادة الطبية
ORGANIZER;CN=${appointment.doctorName}:mailto:doctor@clinic.com
ATTENDEE;ROLE=REQ-PARTICIPANT;PARTSTAT=NEEDS-ACTION;CN=المريض:mailto:patient@example.com
END:VEVENT''';
    }).join('\n');
    return '''BEGIN:VCALENDAR
VERSION:2.0
PRODID:-
CALSCALE:GREGORIAN
METHOD:PUBLISH
$events
END:VCALENDAR''';
  }
  String _formatDateForICS(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');
    return '$year$month${day}T$hour$minute${second}Z';
  }
  String _getICSStatus(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return 'TENTATIVE';
      case AppointmentStatus.approved:
        return 'CONFIRMED';
      case AppointmentStatus.declined:
        return 'CANCELLED';
      case AppointmentStatus.completed:
        return 'CONFIRMED';
      case AppointmentStatus.canceled:
        return 'CANCELLED';
    }
  }
  Future<File> exportStatsToCSV() async {
    final stats = _hiveService.getAppointmentStats();
    final appointments = _hiveService.getAppointments();
    final csvContent = _generateCSVContent(stats, appointments);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/appointment_statistics.csv');
    await file.writeAsString(csvContent);
    return file;
  }
  String _generateCSVContent(Map<String, int> stats, List<Appointment> appointments) {
    final buffer = StringBuffer();
    buffer.writeln('Statistic,Count');
    buffer.writeln('Pending,${stats['pending'] ?? 0}');
    buffer.writeln('Approved,${stats['approved'] ?? 0}');
    buffer.writeln('Completed,${stats['completed'] ?? 0}');
    buffer.writeln('Canceled,${stats['canceled'] ?? 0}');
    buffer.writeln('Today,${stats['today'] ?? 0}');
    buffer.writeln('');
    buffer.writeln('Appointment Details');
    buffer.writeln('ID,Doctor,Date,Time,Status,Patient Phone');
    for (final appointment in appointments) {
      final date = '${appointment.startTime.day}/${appointment.startTime.month}/${appointment.startTime.year}';
      final time = '${appointment.startTime.hour.toString().padLeft(2, '0')}:${appointment.startTime.minute.toString().padLeft(2, '0')}';
      buffer.writeln('${appointment.id},${appointment.doctorName},$date,$time,${appointment.status.name},${appointment.patientPhone}');
    }
    return buffer.toString();
  }
  Future<String> getFilePath(File file) async {
    return file.path;
  }
  Future<bool> fileExists(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    return await file.exists();
  }
  Future<void> deleteFile(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    if (await file.exists()) {
      await file.delete();
    }
  }
  Future<List<FileSystemEntity>> listExportedFiles() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory.listSync();
    return files.where((file) => 
      file.path.endsWith('.json') || 
      file.path.endsWith('.ics') || 
      file.path.endsWith('.csv')
    ).toList();
  }
}
