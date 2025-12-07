// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'membership_card.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MembershipCardAdapter extends TypeAdapter<MembershipCard> {
  @override
  final int typeId = 0;

  @override
  MembershipCard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MembershipCard(
      id: fields[0] as String,
      appName: fields[1] as String,
      qrCodeData: fields[2] as String,
      classification: fields[3] as String,
      qrCodeImagePath: fields[4] as String?,
      createdAt: fields[5] as DateTime,
      updatedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MembershipCard obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.appName)
      ..writeByte(2)
      ..write(obj.qrCodeData)
      ..writeByte(3)
      ..write(obj.classification)
      ..writeByte(4)
      ..write(obj.qrCodeImagePath)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MembershipCardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
