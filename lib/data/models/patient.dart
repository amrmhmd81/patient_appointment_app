import 'package:hive/hive.dart';
part 'patient.g.dart';
@HiveType(typeId: 4)
class Patient extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final int age;
  @HiveField(3)
  final String phone;
  @HiveField(4)
  final String? avatarUrl;
  @HiveField(5)
  final String? gender;
  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.phone,
    this.avatarUrl,
    this.gender,
  });
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'gender': gender,
    };
  }
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Patient',
      age: (json['age'] as num?)?.toInt() ?? 0,
      phone: json['phone']?.toString() ?? '+201000000000',
      avatarUrl: json['avatarUrl']?.toString(),
      gender: json['gender']?.toString(),
    );
  }
  Patient copyWith({
    String? id,
    String? name,
    int? age,
    String? phone,
    String? avatarUrl,
    String? gender,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
    );
  }
}
