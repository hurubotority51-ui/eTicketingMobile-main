import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/user_model.dart';
import '../../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _service;

  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;

  AuthProvider({SupabaseService? service}) : _service = service ?? SupabaseService();

  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final normalizedEmail = _normalizeEmail(email);
      final user = await _service.login(normalizedEmail, password);
      if (user == null) {
        _errorMessage = 'Email atau password salah';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan, coba lagi';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String generateUserId() => const Uuid().v4();

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
        _errorMessage = 'Semua field wajib diisi';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final normalizedEmail = _normalizeEmail(email);
      final allUsers = await _service.getAllUsers();

      if (allUsers.any((u) => _normalizeEmail(u.email) == normalizedEmail)) {
        _errorMessage = 'Email sudah terdaftar';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        id:        generateUserId(),
        name:      name,
        email:     normalizedEmail,
        password:  password,
        role:      UserRole.user,
        createdAt: DateTime.now(),
      );
      await _service.createUser(newUser);
      _currentUser = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    final normalizedEmail = _normalizeEmail(email);
    final allUsers = await _service.getAllUsers();
    final exists   = allUsers.any((u) => _normalizeEmail(u.email) == normalizedEmail);
    _isLoading = false;
    notifyListeners();
    return exists;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}