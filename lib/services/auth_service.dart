import '../models/user.dart';

class AuthService {
  // Lista korisnika (za sada u memoriji, kasnije će u bazu)
  final List<User> _users = [];
  User? _currentUser;

  AuthService() {
    _initMockUsers();
  }

  void _initMockUsers() {
    _users.addAll([
      User(
        id: '1',
        username: 'admin',
        password: 'admin123',
        fullName: 'Administrator',
        role: UserRole.admin,
        createdAt: DateTime.now(),
      ),
      User(
        id: '2',
        username: 'marko',
        password: '1234',
        fullName: 'Marko Marković',
        role: UserRole.waiter,
        createdAt: DateTime.now(),
      ),
      User(
        id: '3',
        username: 'jelena',
        password: '1234',
        fullName: 'Jelena Jovanović',
        role: UserRole.waiter,
        createdAt: DateTime.now(),
      ),
    ]);
  }

  // Login funkcija
  Future<bool> login(String username, String password) async {
    // Simuliramo čekanje kao na serveru
    await Future.delayed(const Duration(milliseconds: 500));

    final user = _users.firstWhere(
          (u) => u.username == username && u.password == password,
      orElse: () => null as User,
    );

    if (user != null) {
      _currentUser = user;
      return true;
    }
    return false;
  }

  // Dohvati trenutnog korisnika
  User? getCurrentUser() => _currentUser;

  // Provjera da li je admin
  bool isAdmin() {
    return _currentUser?.role == UserRole.admin;
  }

  // Odjava
  void logout() {
    _currentUser = null;
  }

  // Dohvati sve kelnera (za admina)
  List<User> getAllWaiters() {
    return _users.where((u) => u.role == UserRole.waiter).toList();
  }
}