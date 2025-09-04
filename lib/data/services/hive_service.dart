import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:patient_appointment_app/data/models/appointment.dart';
import 'package:patient_appointment_app/data/models/doctor.dart';
import 'package:patient_appointment_app/data/models/patient.dart';
class HiveService {
  static const String _doctorBoxName = 'doctors';
  static const String _appointmentBoxName = 'appointments';
  static const String _patientBoxName = 'patients';
  static const String _userBoxName = 'user';
  static const String _isFirstLaunchKey = 'isFirstLaunch';
  static const String _userPhoneKey = 'userPhone';
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _isAdminKey = 'isAdmin';
  late Box<Doctor> _doctorBox;
  late Box<Appointment> _appointmentBox;
  late Box<Patient> _patientBox;
  late Box _userBox;
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();
  Future<void> init() async {
    await Hive.initFlutter();
    _doctorBox = await Hive.openBox<Doctor>(_doctorBoxName);
    _appointmentBox = await Hive.openBox<Appointment>(_appointmentBoxName);
    _patientBox = await Hive.openBox<Patient>(_patientBoxName);
    _userBox = await Hive.openBox(_userBoxName);
    await _loadSeedDataIfNeeded();
  }
  Future<void> _loadSeedDataIfNeeded() async {
    await clearAllData();
    await _loadSeedDoctors();
    await _loadSeedPatients();
    await _loadTestAppointments();
    await _userBox.put(_userPhoneKey, '+201000000000');
    await _userBox.put(_isLoggedInKey, true);
    await _userBox.put(_isAdminKey, false);
    await _userBox.put(_isFirstLaunchKey, false);
  }
  Future<void> _loadSeedPatients() async {
    final String jsonString = await rootBundle.loadString('assets/seed/seed_patients.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final List<dynamic> patientsJson = jsonData['patients'];
    for (var patientJson in patientsJson) {
      final patient = Patient.fromJson(patientJson);
      await _patientBox.put(patient.id, patient);
    }
    getPatients();
  }
  Future<void> _loadSeedDoctors() async {
    final String jsonString = await rootBundle.loadString('assets/seed/seed_doctors.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final List<dynamic> doctorsJson = jsonData['doctors'];
    for (var doctorJson in doctorsJson) {
      final doctor = Doctor.fromJson(doctorJson);
      await addDoctor(doctor);
    }
    getDoctors();
  }
  Future<void> _loadTestAppointments() async {
    final now = DateTime.now();
    final doctors = getDoctors();
    if (doctors.isNotEmpty) {
      await _loadUpcomingAppointments(now, doctors);
      await _loadMissedAppointments(now, doctors);
      await _loadCompletedAppointments(now, doctors);
    }
  }
  Future<void> _loadUpcomingAppointments(DateTime now, List<Doctor> doctors) async {
    final upcomingData = [
      {'name': 'Anupama Gurung', 'age': 32, 'time': '10:00', 'id': 'p1'},
      {'name': 'Deepa Gupta', 'age': 27, 'time': '10:30', 'id': 'p2'},
      {'name': 'Ankur Sharma', 'age': 24, 'time': '11:00', 'id': 'p3'},
      {'name': 'Neelam Singh', 'age': 31, 'time': '11:30', 'id': 'p4'},
      {'name': 'Jayshree Singhal', 'age': 48, 'time': '12:00', 'id': 'p5'},
      {'name': 'Mridul Varshney', 'age': 30, 'time': '12:30', 'id': 'p6'},
      {'name': 'Leena Dutta', 'age': 33, 'time': '16:00', 'id': 'p7'},
    ];
    String defaultPhone = '+201000000000';
    for (int i = 0; i < upcomingData.length; i++) {
      final data = upcomingData[i];
      final doctor = doctors[i % doctors.length];
      final timeParts = data['time'].toString().split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final appointmentTime = DateTime(now.year, now.month, now.day, hour, minute);
      final finalTime = appointmentTime.isBefore(now) 
          ? appointmentTime.add(const Duration(days: 1))
          : appointmentTime.add(const Duration(hours: 2)); // Add 2 hours to ensure it's in future
      final appointment = Appointment.create(
        doctorId: doctor.id,
        doctorName: doctor.name,
        startTime: finalTime,
        patientPhone: defaultPhone, // Use the default phone for all appointments
        patientId: data['id'] as String,
        patientName: data['name'] as String,
        patientAge: data['age'] as int,
        notes: 'Regular checkup appointment',
      );
      final approvedAppointment = appointment.copyWith(
        status: AppointmentStatus.approved,
      );
      await addAppointment(approvedAppointment);
    }
  }
  Future<void> _loadMissedAppointments(DateTime now, List<Doctor> doctors) async {
    final missedData = [
      {'name': 'Preeti Semwal', 'age': 27, 'time': '10:00', 'id': 'p8'},
      {'name': 'Rakendu Das', 'age': 28, 'time': '09:30', 'id': 'p9'},
    ];
    String defaultPhone = '+201000000000';
    for (int i = 0; i < missedData.length; i++) {
      final data = missedData[i];
      final doctor = doctors[i % doctors.length];
      final timeParts = data['time'].toString().split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final appointment = Appointment.create(
        doctorId: doctor.id,
        doctorName: doctor.name,
        startTime: DateTime(now.year, now.month, now.day - 2, hour, minute), // 2 days ago
        patientPhone: defaultPhone, // Use the default phone for all appointments
        patientId: data['id'] as String,
        patientName: data['name'] as String,
        patientAge: data['age'] as int,
        notes: 'Missed appointment',
      );
      final missedAppointmentUpdated = appointment.copyWith(
        status: AppointmentStatus.declined,
      );
      await addAppointment(missedAppointmentUpdated);
    }
  }
  Future<void> _loadCompletedAppointments(DateTime now, List<Doctor> doctors) async {
    final completedData = [
      {'name': 'Poonam Bhatt', 'age': 24, 'time': '17:00', 'id': 'p10'},
      {'name': 'Aiswarya Rohilla', 'age': 32, 'time': '16:00', 'id': 'p11'},
      {'name': 'Anant Sagar', 'age': 37, 'time': '12:30', 'id': 'p12'},
      {'name': 'Deepmala Rey', 'age': 52, 'time': '12:00', 'id': 'p13'},
    ];
    String defaultPhone = '+201000000000';
    for (int i = 0; i < completedData.length; i++) {
      final data = completedData[i];
      final doctor = doctors[i % doctors.length];
      final timeParts = data['time'].toString().split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final appointment = Appointment.create(
        doctorId: doctor.id,
        doctorName: doctor.name,
        startTime: DateTime(now.year, now.month, now.day - 1, hour, minute), // Yesterday
        patientPhone: defaultPhone, // Use the default phone for all appointments
        patientId: data['id'] as String,
        patientName: data['name'] as String,
        patientAge: data['age'] as int,
        notes: 'Completed appointment',
      );
      final completedAppointmentUpdated = appointment.copyWith(
        status: AppointmentStatus.completed,
      );
      await addAppointment(completedAppointmentUpdated);
    }
  }
  List<Doctor> getDoctors() {
    return _doctorBox.values.toList();
  }
  Doctor? getDoctorById(String? id) {
    if (id == null || id.isEmpty) return null;
    try {
      final doctors = _doctorBox.values.where((doctor) => doctor.id == id);
      return doctors.isEmpty ? null : doctors.first;
    } catch (e) {
      return null;
    }
  }
  List<Doctor> searchDoctors({
    String? query,
    String? specialty,
  }) {
    List<Doctor> doctors = getDoctors();
    if (query != null && query.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.name.toLowerCase().contains(query.toLowerCase()) ||
        doctor.specialty.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    if (specialty != null && specialty.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.specialty.toLowerCase() == specialty.toLowerCase()
      ).toList();
    }
    return doctors;
  }
  List<String> getSpecialties() {
    final doctors = getDoctors();
    final specialties = doctors.map((doctor) => doctor.specialty).toSet();
    return specialties.toList()..sort();
  }
  Future<void> addDoctor(Doctor doctor) async {
    await _doctorBox.put(doctor.id, doctor);
  }
  Future<void> updateDoctor(Doctor doctor) async {
    await _doctorBox.put(doctor.id, doctor);
  }
  Future<void> deleteDoctor(String doctorId) async {
    await _doctorBox.delete(doctorId);
  }
  List<Appointment> getAppointments() {
    return _appointmentBox.values.toList();
  }
  List<Appointment> getAppointmentsByStatus(AppointmentStatus status) {
    return _appointmentBox.values
        .where((appointment) => appointment.status == status)
        .toList();
  }
  List<Appointment> getUpcomingAppointments() {
    final now = DateTime.now();
    final allAppointments = _appointmentBox.values.toList();
    final pendingOrApproved = allAppointments
        .where((appointment) =>
            appointment.status == AppointmentStatus.pending ||
            appointment.status == AppointmentStatus.approved)
        .toList();
    final upcoming = pendingOrApproved
        .where((appointment) => appointment.startTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return upcoming;
  }
  List<Appointment> getMissedAppointments() {
    return _appointmentBox.values
        .where((appointment) => appointment.status == AppointmentStatus.declined)
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }
  List<Appointment> getCompletedAppointments() {
    return _appointmentBox.values
        .where((appointment) => appointment.status == AppointmentStatus.completed)
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }
  List<Appointment> getAppointmentsByDoctor(String doctorId) {
    return _appointmentBox.values
        .where((appointment) => appointment.doctorId == doctorId)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
  List<Appointment> getTodayAppointmentsByDoctor(String doctorId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    return _appointmentBox.values
        .where((appointment) => appointment.doctorId == doctorId)
        .where((appointment) =>
            appointment.startTime.isAfter(today) &&
            appointment.startTime.isBefore(tomorrow))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
  Appointment? getAppointmentById(String id) {
    try {
      return _appointmentBox.values.firstWhere(
        (appointment) => appointment.id == id,
        orElse: () => throw Exception('Appointment not found'),
      );
    } catch (e) {
      return null;
    }
  }
  Future<void> addAppointment(Appointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
  }
  Future<void> updateAppointment(Appointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
  }
  Future<void> deleteAppointment(String appointmentId) async {
    await _appointmentBox.delete(appointmentId);
  }
  bool isTimeSlotAvailable(String doctorId, DateTime startTime, {String? excludeAppointmentId}) {
    final endTime = startTime.add(const Duration(minutes: 30));
    final conflictingAppointments = _appointmentBox.values.where((appointment) {
      if (appointment.doctorId != doctorId) return false;
      if (excludeAppointmentId != null && appointment.id == excludeAppointmentId) return false;
      if (appointment.status != AppointmentStatus.pending &&
          appointment.status != AppointmentStatus.approved) {
        return false;
      }
      final appointmentEndTime = appointment.startTime.add(const Duration(minutes: 30));
      return (startTime.isBefore(appointmentEndTime) && endTime.isAfter(appointment.startTime));
    });
    return conflictingAppointments.isEmpty;
  }
  bool isPastDateTime(DateTime dateTime) {
    return dateTime.isBefore(DateTime.now());
  }
  List<String> getAvailableTimeSlots(String doctorId, DateTime date) {
    final doctor = getDoctorById(doctorId);
    if (doctor == null) return [];
    final weekday = date.weekday;
    final workDay = doctor.workDays.firstWhere(
      (wd) => wd.weekday == weekday,
      orElse: () => WorkDay(weekday: weekday, slots: []),
    );
    if (workDay.slots.isEmpty) return [];
    final availableSlots = <String>[];
    for (final slot in workDay.slots) {
      final slotTime = _parseTimeSlot(date, slot);
      if (isTimeSlotAvailable(doctorId, slotTime)) {
        availableSlots.add(slot);
      }
    }
    return availableSlots;
  }
  DateTime _parseTimeSlot(DateTime date, String timeSlot) {
    final timeParts = timeSlot.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
  Map<String, int> getAppointmentStats() {
    final appointments = getAppointments();
    int pending = 0;
    int approved = 0;
    int completed = 0;
    int canceled = 0;
    int today = 0;
    for (final appointment in appointments) {
      switch (appointment.status) {
        case AppointmentStatus.pending:
          pending++;
          break;
        case AppointmentStatus.approved:
          approved++;
          if (appointment.isToday) today++;
          break;
        case AppointmentStatus.completed:
          completed++;
          break;
        case AppointmentStatus.canceled:
          canceled++;
          break;
        case AppointmentStatus.declined:
          break;
      }
    }
    return {
      'pending': pending,
      'approved': approved,
      'completed': completed,
      'canceled': canceled,
      'today': today,
    };
  }
  void updateMissedAppointments() {
    final now = DateTime.now();
    final appointments = _appointmentBox.values.where((appointment) =>
        appointment.status == AppointmentStatus.pending ||
        appointment.status == AppointmentStatus.approved);
    for (final appointment in appointments) {
      if (appointment.startTime.isBefore(now)) {
        final updatedAppointment = appointment.copyWith(
          status: AppointmentStatus.declined, 
        );
        updateAppointment(updatedAppointment);
      }
    }
  }
  bool get isLoggedIn => _userBox.get(_isLoggedInKey, defaultValue: false);
  bool get isAdmin => _userBox.get(_isAdminKey, defaultValue: false);
  String? get userPhone => _userBox.get(_userPhoneKey);
  Future<void> login(String phone, {bool isAdmin = false}) async {
    await _userBox.put(_userPhoneKey, phone);
    await _userBox.put(_isLoggedInKey, true);
    await _userBox.put(_isAdminKey, isAdmin);
  }
  Future<void> logout() async {
    await _userBox.put(_isLoggedInKey, false);
    await _userBox.put(_isAdminKey, false);
  }
  Future<void> toggleAdminMode() async {
    final currentAdminStatus = _userBox.get(_isAdminKey, defaultValue: false);
    await _userBox.put(_isAdminKey, !currentAdminStatus);
  }
  void dispose() {
    _doctorBox.close();
    _appointmentBox.close();
    _userBox.close();
  }
  Map<String, dynamic> exportData() {
    return {
      'doctors': getDoctors().map((d) => d.toJson()).toList(),
      'appointments': getAppointments().map((a) => a.toJson()).toList(),
    };
  }
  Future<void> clearAllAppointments() async {
    await _appointmentBox.clear();
  }
  Future<void> clearAllData() async {
    await _doctorBox.clear();
    await _appointmentBox.clear();
    await _patientBox.clear();
    await _userBox.clear();
  }
  List<Patient> getPatients() {
    return _patientBox.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
  List<Appointment> getAppointmentsNeedingNotifications() {
    final now = DateTime.now();
    final oneHourFromNow = now.add(const Duration(hours: 1));
    return _appointmentBox.values.where((appointment) {
      if (appointment.status != AppointmentStatus.approved) return false;
      return appointment.startTime.isAfter(now) && 
             appointment.startTime.isBefore(oneHourFromNow);
    }).toList();
  }
  List<Doctor> searchDoctorsAdvanced({
    String? query,
    String? specialty,
    List<int>? availableWeekdays,
    String? availableTime,
  }) {
    List<Doctor> doctors = getDoctors();
    if (query != null && query.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.name.toLowerCase().contains(query.toLowerCase()) ||
        doctor.specialty.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    if (specialty != null && specialty.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.specialty.toLowerCase() == specialty.toLowerCase()
      ).toList();
    }
    if (availableWeekdays != null && availableWeekdays.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.workDays.any((workDay) => availableWeekdays.contains(workDay.weekday))
      ).toList();
    }
    if (availableTime != null && availableTime.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.workDays.any((workDay) => workDay.slots.contains(availableTime))
      ).toList();
    }
    return doctors;
  }
  bool validateAppointmentData({
    required String doctorId,
    required DateTime startTime,
    required String patientPhone,
  }) {
    final doctor = getDoctorById(doctorId);
    if (doctor == null) return false;
    if (isPastDateTime(startTime)) return false;
    if (!isTimeSlotAvailable(doctorId, startTime)) return false;
    if (patientPhone.isEmpty || patientPhone.length < 10) return false;
    return true;
  }
  Future<Map<String, dynamic>> createBackup() async {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'version': '1.0.0',
      'data': exportData(),
      'user': {
        'phone': userPhone,
        'isLoggedIn': isLoggedIn,
        'isAdmin': isAdmin,
      },
    };
  }
  Future<void> restoreFromBackup(Map<String, dynamic> backup) async {
    try {
      await clearAllData();
      final doctorsData = backup['data']['doctors'] as List;
      for (final doctorData in doctorsData) {
        final doctor = Doctor.fromJson(doctorData);
        await addDoctor(doctor);
      }
      final appointmentsData = backup['data']['appointments'] as List;
      for (final appointmentData in appointmentsData) {
        final appointment = Appointment.fromJson(appointmentData);
        await addAppointment(appointment);
      }
      final userData = backup['user'] as Map<String, dynamic>;
      if (userData['phone'] != null) {
        await _userBox.put(_userPhoneKey, userData['phone']);
      }
      if (userData['isLoggedIn'] != null) {
        await _userBox.put(_isLoggedInKey, userData['isLoggedIn']);
      }
      if (userData['isAdmin'] != null) {
        await _userBox.put(_isAdminKey, userData['isAdmin']);
      }
    } catch (e) {
      rethrow;
    }
  }
}
