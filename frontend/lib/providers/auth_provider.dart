import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _authService.login(email, password);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password, String role, String? studentID) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _authService.register(name, email, password, role, studentID);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> tryAutoLogin() async {
    print('Starting auto login check...');
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _authService.getToken().timeout(const Duration(seconds: 5));
      print('Token found: ${token != null}');
      if (token != null) {
        _user = await _authService.getUserProfile(token).timeout(const Duration(seconds: 5));
        print('User found: ${_user != null}');
      }
    } catch (e) {
      print('Auto login failed: $e');
    } finally {
      _isLoading = false;
      print('Auto login complete, isLoading = $_isLoading');
      notifyListeners();
    }
  }

  void logout() {
    _authService.logout();
    _user = null;
    notifyListeners();
  }
}
