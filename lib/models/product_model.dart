import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 1)
class ProductModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String sellerId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late double price;

  @HiveField(4)
  late int stock;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  late DateTime updatedAt;

  @HiveField(7)
  late bool isActive;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });
}
