class User {
  final String id;
  final String username;
  final String password;
  final String fullName;
  final UserRole role;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
    required this.createdAt,
  });
}

enum UserRole {
  admin,
  waiter,
}