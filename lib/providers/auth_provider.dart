import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isLoading = false;

  AuthProvider() {
    _currentUser = _authService.getCurrentUser();
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isLoading => _isLoading;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.login(username, password);

    if (success) {
      _currentUser = _authService.getCurrentUser();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  void logout() {
    _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}