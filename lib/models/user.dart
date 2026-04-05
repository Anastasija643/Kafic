import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 4)
enum UserRole {
  @HiveField(0) admin,
  @HiveField(1) waiter,
}

@HiveType(typeId: 5)
class User extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String username;
  @HiveField(2)
  final String password;
  @HiveField(3)
  final String fullName;
  @HiveField(4)
  final UserRole role;
  @HiveField(5)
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