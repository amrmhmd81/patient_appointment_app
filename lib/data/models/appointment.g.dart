part of 'appointment.dart';
class AppointmentAdapter extends TypeAdapter<Appointment> {
  @override
  final int typeId = 2;
  @override
  Appointment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Appointment(
      id: fields[0] as String,
      doctorId: fields[1] as String,
      doctorName: fields[2] as String,
      startTime: fields[3] as DateTime,
      status: fields[4] as AppointmentStatus,
      createdAt: fields[5] as DateTime,
      patientPhone: fields[6] as String,
      notes: fields[7] as String?,
      patientId: fields[8] as String,
      patientName: fields[9] as String,
      patientAge: fields[10] as int,
    );
  }
  @override
  void write(BinaryWriter writer, Appointment obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.doctorId)
      ..writeByte(2)
      ..write(obj.doctorName)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.patientPhone)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.patientId)
      ..writeByte(9)
      ..write(obj.patientName)
      ..writeByte(10)
      ..write(obj.patientAge);
  }
  @override
  int get hashCode => typeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
class AppointmentStatusAdapter extends TypeAdapter<AppointmentStatus> {
  @override
  final int typeId = 3;
  @override
  AppointmentStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AppointmentStatus.pending;
      case 1:
        return AppointmentStatus.approved;
      case 2:
        return AppointmentStatus.declined;
      case 3:
        return AppointmentStatus.completed;
      case 4:
        return AppointmentStatus.canceled;
      default:
        return AppointmentStatus.pending;
    }
  }
  @override
  void write(BinaryWriter writer, AppointmentStatus obj) {
    switch (obj) {
      case AppointmentStatus.pending:
        writer.writeByte(0);
        break;
      case AppointmentStatus.approved:
        writer.writeByte(1);
        break;
      case AppointmentStatus.declined:
        writer.writeByte(2);
        break;
      case AppointmentStatus.completed:
        writer.writeByte(3);
        break;
      case AppointmentStatus.canceled:
        writer.writeByte(4);
        break;
    }
  }
  @override
  int get hashCode => typeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
