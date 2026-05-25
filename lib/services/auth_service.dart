
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  static const String _usersBox = 'users';
  static const String _sessionBox = 'session';

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> init() async {
    final sessionBox = Hive.box(_sessionBox);
    final savedUserId = sessionBox.get('currentUserId');
    if (savedUserId != null) {
      final usersBox = Hive.box<UserModel>(_usersBox);
      final user = usersBox.get(savedUserId);
      if (user != null && user.isActive) {
        _currentUser = user;
        notifyListeners();
      } else {
        sessionBox.delete('currentUserId');
      }
    }
  }

  Future<String?> registerAdmin({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final usersBox = Hive.box<UserModel>(_usersBox);

      final exists = usersBox.values.any(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
      );
      if (exists) return 'Email already registered.';

      final user = UserModel(
        id: const Uuid().v4(),
        email: email.toLowerCase().trim(),
        passwordHash: _hashPassword(password),
        role: 'admin',
        isActive: true,
        createdAt: DateTime.now(),
        isFirstLogin: false,
      );
      await usersBox.put(user.id, user);
      return null;
    } catch (e) {
      return 'Registration failed: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> createSeller({
    required String email,
    required String tempPassword,
  }) async {
    _setLoading(true);
    try {
      final usersBox = Hive.box<UserModel>(_usersBox);

      final exists = usersBox.values.any(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
      );
      if (exists) return 'Email already registered.';

      final user = UserModel(
        id: const Uuid().v4(),
        email: email.toLowerCase().trim(),
        passwordHash: _hashPassword(tempPassword),
        role: 'seller',
        isActive: true,
        createdAt: DateTime.now(),
        isFirstLogin: true,
      );
      await usersBox.put(user.id, user);
      return null;
    } catch (e) {
      return 'Failed to create seller: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<({String? error, UserModel? user})> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      final usersBox = Hive.box<UserModel>(_usersBox);
      final hash = _hashPassword(password);

      UserModel? found;
      for (final u in usersBox.values) {
        if (u.email.toLowerCase() == email.toLowerCase().trim() &&
            u.passwordHash == hash) {
          found = u;
          break;
        }
      }

      if (found == null) {
        _error = 'Invalid email or password.';
        return (error: _error, user: null);
      }
      if (!found.isActive) {
        _error = 'Account is deactivated. Contact admin.';
        return (error: _error, user: null);
      }

      _currentUser = found;
      final sessionBox = Hive.box(_sessionBox);
      await sessionBox.put('currentUserId', found.id);

      notifyListeners();
      return (error: null, user: found);
    } catch (e) {
      _error = 'Login failed: $e';
      return (error: _error, user: null);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final sessionBox = Hive.box(_sessionBox);
    await sessionBox.delete('currentUserId');
    notifyListeners();
  }

  Future<String?> completeSellerProfile({
    required String shopName,
    required String address,
    String? photoPath,
  }) async {
    if (_currentUser == null) return 'Not logged in.';
    try {
      _currentUser!.shopName = shopName;
      _currentUser!.shopAddress = address;
      _currentUser!.profilePhotoPath = photoPath;
      _currentUser!.isFirstLogin = false;
      await _currentUser!.save();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Failed to save profile: $e';
    }
  }

  List<UserModel> getAllSellers() {
    final usersBox = Hive.box<UserModel>(_usersBox);
    return usersBox.values.where((u) => u.role == 'seller').toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<String?> toggleSellerActive(String sellerId) async {
    try {
      final usersBox = Hive.box<UserModel>(_usersBox);
      final seller = usersBox.get(sellerId);
      if (seller == null) return 'Seller not found.';
      seller.isActive = !seller.isActive;
      await seller.save();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Failed to update seller: $e';
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
