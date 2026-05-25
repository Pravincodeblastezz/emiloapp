import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String email;

  @HiveField(2)
  late String passwordHash;

  @HiveField(3)
  late String role;

  @HiveField(4)
  late bool isActive;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  bool isFirstLogin;

  @HiveField(7)
  String? shopName;

  @HiveField(8)
  String? shopAddress;

  @HiveField(9)
  String? profilePhotoPath;

  UserModel({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    this.isFirstLogin = false,
    this.shopName,
    this.shopAddress,
    this.profilePhotoPath,
  });
}
