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
  // Dohvatanje liste kelnera
  List<User> get allWaiters => _authService.getAllWaiters();

  // Dodavanje novog kelnera
  Future<void> addWaiter(String fullName, String username, String password) async {
    final newWaiter = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Generišemo jedinstven ID
      username: username,
      password: password,
      fullName: fullName,
      role: UserRole.waiter,
      createdAt: DateTime.now(),
    );
    await _authService.addWaiter(newWaiter);
    notifyListeners(); // Osvježavamo UI
  }

  // Brisanje kelnera
  Future<void> deleteWaiter(String id) async {
    await _authService.deleteWaiter(id);
    notifyListeners(); // Osvježavamo UI
  }
}