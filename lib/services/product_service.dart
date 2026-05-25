import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';

class ProductService extends ChangeNotifier {
  static const String _productsBox = 'products';

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ProductModel> getSellerProducts(String sellerId) {
    final box = Hive.box<ProductModel>(_productsBox);
    return box.values
        .where((p) => p.sellerId == sellerId)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<ProductModel> getAllActiveProducts() {
    final box = Hive.box<ProductModel>(_productsBox);
    return box.values.where((p) => p.isActive).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<ProductModel> getAllProducts() {
    final box = Hive.box<ProductModel>(_productsBox);
    return box.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> setSellerProductsActive(String sellerId, bool active) async {
    final box = Hive.box<ProductModel>(_productsBox);
    for (final product in box.values.where((p) => p.sellerId == sellerId)) {
      product.isActive = active;
      await product.save();
    }
    notifyListeners();
  }

  Future<String?> createProduct({
    required String sellerId,
    required String title,
    required double price,
    required int stock,
  }) async {
    if (title.trim().isEmpty) return 'Title is required.';
    if (price <= 0) return 'Price must be greater than 0.';
    if (stock < 0) return 'Stock cannot be negative.';

    _setLoading(true);
    try {
      final box = Hive.box<ProductModel>(_productsBox);
      final now = DateTime.now();
      final product = ProductModel(
        id: const Uuid().v4(),
        sellerId: sellerId,
        title: title.trim(),
        price: price,
        stock: stock,
        createdAt: now,
        updatedAt: now,
        isActive: true,
      );
      await box.put(product.id, product);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Failed to create product: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> updateProduct({
    required String productId,
    required String title,
    required double price,
    required int stock,
  }) async {
    if (title.trim().isEmpty) return 'Title is required.';
    if (price <= 0) return 'Price must be greater than 0.';
    if (stock < 0) return 'Stock cannot be negative.';

    _setLoading(true);
    try {
      final box = Hive.box<ProductModel>(_productsBox);
      final product = box.get(productId);
      if (product == null) return 'Product not found.';

      product.title = title.trim();
      product.price = price;
      product.stock = stock;
      product.updatedAt = DateTime.now();
      await product.save();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Failed to update product: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> deleteProduct(String productId) async {
    _setLoading(true);
    try {
      final box = Hive.box<ProductModel>(_productsBox);
      final product = box.get(productId);
      if (product == null) return 'Product not found.';
      await product.delete();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Failed to delete product: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
