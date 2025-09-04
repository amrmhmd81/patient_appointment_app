import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
part 'appointment.g.dart';
@HiveType(typeId: 2)
class Appointment extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String doctorId;
  @HiveField(2)
  final String doctorName;
  @HiveField(3)
  final DateTime startTime; // Changed from appointmentDateTime to startTime
  @HiveField(4)
  final AppointmentStatus status; // Changed to enum
  @HiveField(5)
  final DateTime createdAt;
  @HiveField(6)
  final String patientPhone; // Added patient phone
  @HiveField(7)
  final String? notes; // Optional notes
  @HiveField(8)
  final String patientId; // Patient ID
  @HiveField(9)
  final String patientName; // Patient name
  @HiveField(10)
  final int patientAge; // Patient age
  Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.startTime,
    required this.status,
    required this.createdAt,
    required this.patientPhone,
    this.notes,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
  });
  factory Appointment.create({
    required String doctorId,
    required String doctorName,
    required DateTime startTime,
    required String patientPhone,
    required String patientId,
    required String patientName,
    required int patientAge,
    String? notes,
  }) {
    return Appointment(
      id: const Uuid().v4(),
      doctorId: doctorId,
      doctorName: doctorName,
      startTime: startTime,
      status: AppointmentStatus.pending,
      createdAt: DateTime.now(),
      patientPhone: patientPhone,
      notes: notes,
      patientId: patientId,
      patientName: patientName,
      patientAge: patientAge,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'startTime': startTime.toIso8601String(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'patientPhone': patientPhone,
      'notes': notes,
      'patientId': patientId,
      'patientName': patientName,
      'patientAge': patientAge,
    };
  }
  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      doctorName: json['doctorName']?.toString() ?? 'Unknown Doctor',
      startTime: DateTime.tryParse(json['startTime']?.toString() ?? '') ?? DateTime.now(),
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == json['status']?.toString(),
        orElse: () => AppointmentStatus.pending,
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      patientPhone: json['patientPhone']?.toString() ?? '+201000000000',
      notes: json['notes']?.toString(),
      patientId: json['patientId']?.toString() ?? '',
      patientName: json['patientName']?.toString() ?? 'Unknown Patient',
      patientAge: (json['patientAge'] as num?)?.toInt() ?? 0,
    );
  }
  Appointment copyWith({
    String? id,
    String? doctorId,
    String? doctorName,
    DateTime? startTime,
    AppointmentStatus? status,
    DateTime? createdAt,
    String? patientPhone,
    String? notes,
    String? patientId,
    String? patientName,
    int? patientAge,
  }) {
    return Appointment(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      startTime: startTime ?? this.startTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      patientPhone: patientPhone ?? this.patientPhone,
      notes: notes ?? this.notes,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      patientAge: patientAge ?? this.patientAge,
    );
  }
  DateTime get endTime => startTime.add(const Duration(minutes: 30));
  bool get isToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final appointmentDate = DateTime(startTime.year, startTime.month, startTime.day);
    return today.isAtSameMomentAs(appointmentDate);
  }
  bool get isPast => startTime.isBefore(DateTime.now());
  bool get isUpcoming => startTime.isAfter(DateTime.now());
  @override
  String toString() {
    return 'Appointment(id: $id, doctor: $doctorName, startTime: $startTime, status: $status)';
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Appointment && other.id == id;
  }
  @override
  int get hashCode => id.hashCode;
}
@HiveType(typeId: 3)
enum AppointmentStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  approved,
  @HiveField(2)
  declined,
  @HiveField(3)
  completed,
  @HiveField(4)
  canceled,
}
extension AppointmentStatusExtension on AppointmentStatus {
  String get displayName {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.approved:
        return 'Approved';
      case AppointmentStatus.declined:
        return 'Declined';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.canceled:
        return 'Canceled';
    }
  }
  bool get canBeRescheduled {
    return this == AppointmentStatus.pending || this == AppointmentStatus.approved;
  }
  bool get canBeCanceled {
    return this == AppointmentStatus.pending || this == AppointmentStatus.approved;
  }
  bool get isActive {
    return this == AppointmentStatus.pending || this == AppointmentStatus.approved;
  }
}
