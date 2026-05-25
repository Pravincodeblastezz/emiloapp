// lib/models/user_model.g.dart
// GENERATED CODE - Manually written to avoid build_runner in this setup

part of 'user_model.dart';

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      email: fields[1] as String,
      passwordHash: fields[2] as String,
      role: fields[3] as String,
      isActive: fields[4] as bool,
      createdAt: fields[5] as DateTime,
      isFirstLogin: fields[6] as bool,
      shopName: fields[7] as String?,
      shopAddress: fields[8] as String?,
      profilePhotoPath: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.passwordHash)
      ..writeByte(3)
      ..write(obj.role)
      ..writeByte(4)
      ..write(obj.isActive)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.isFirstLogin)
      ..writeByte(7)
      ..write(obj.shopName)
      ..writeByte(8)
      ..write(obj.shopAddress)
      ..writeByte(9)
      ..write(obj.profilePhotoPath);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}
