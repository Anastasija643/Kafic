import 'package:hive/hive.dart';
import '../models/user.dart';

class AuthService {
  final Box<User> _userBox = Hive.box<User>('users');
  User? _currentUser;

  Future<bool> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // Tražimo korisnika u bazi
      final user = _userBox.values.firstWhere(
            (u) => u.username == username && u.password == password,
      );

      _currentUser = user;
      return true;
    } catch (e) {
      // Ako firstWhere ne nađe ništa, baca grešku, pa vraćamo false
      return false;
    }
  }

  User? getCurrentUser() => _currentUser;

  bool isAdmin() {
    return _currentUser?.role == UserRole.admin;
  }

  void logout() {
    _currentUser = null;
  }

  List<User> getAllWaiters() {
    return _userBox.values.where((u) => u.role == UserRole.waiter).toList();
  }
  // ADMIN FUNKCIJE ZA KELNERE
  Future<void> addWaiter(User waiter) async {
    await _userBox.put(waiter.id, waiter);
  }

  Future<void> deleteWaiter(String id) async {
    await _userBox.delete(id);
  }
}