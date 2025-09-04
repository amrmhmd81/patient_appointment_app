import 'package:hive/hive.dart';
part 'doctor.g.dart';
@HiveType(typeId: 0)
class Doctor extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String specialty;
  @HiveField(3)
  final String avatarUrl;
  @HiveField(4)
  final List<WorkDay> workDays;
  @HiveField(5)
  final String phone;
  Doctor({
    required this.id, 
    required this.name, 
    required this.specialty, 
    required this.avatarUrl, 
    required this.workDays,
    required this.phone,
  });
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'avatarUrl': avatarUrl,
      'workDays': workDays.map((workDay) => workDay.toJson()).toList(),
      'phone': phone,
    };
  }
  factory Doctor.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['name'] == null || json['specialty'] == null || 
        json['avatarUrl'] == null || json['workDays'] == null || json['phone'] == null) {
      throw const FormatException('Invalid JSON: missing required fields');
    }
    return Doctor(
      id: json['id'].toString(),
      name: json['name'].toString(),
      specialty: json['specialty'].toString(),
      avatarUrl: json['avatarUrl'].toString(),
      workDays: (json['workDays'] as List)
          .map((workDayJson) => WorkDay.fromJson(workDayJson as Map<String, dynamic>))
          .toList(),
      phone: json['phone'].toString(),
    );
  }
  Doctor copyWith({
    String? id,
    String? name,
    String? specialty,
    String? avatarUrl,
    List<WorkDay>? workDays,
    String? phone,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      workDays: workDays ?? this.workDays,
      phone: phone ?? this.phone,
    );
  }
  @override
  String toString() {
    return 'Doctor(id: $id, name: $name, specialty: $specialty)';
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Doctor && other.id == id;
  }
  @override
  int get hashCode => id.hashCode;
}
@HiveType(typeId: 1)
class WorkDay extends HiveObject {
  @HiveField(0)
  final int weekday;
  @HiveField(1)
  final List<String> slots;
  WorkDay({
    required this.weekday,
    required this.slots,
  });
  Map<String, dynamic> toJson() {
    return {
      'weekday': weekday,
      'slots': slots,
    };
  }
  factory WorkDay.fromJson(Map<String, dynamic> json) {
    if (json['weekday'] == null || json['slots'] == null) {
      throw const FormatException('Invalid JSON: missing required fields');
    }
    return WorkDay(
      weekday: (json['weekday'] as num).toInt(),
      slots: List<String>.from(json['slots']),
    );
  }
  String get weekdayName {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 
      'Friday', 'Saturday', 'Sunday'
    ];
    return weekdays[weekday - 1]; // weekday is 1-based
  }
  @override
  String toString() {
    return 'WorkDay(weekday: $weekdayName, slots: $slots)';
  }
}
