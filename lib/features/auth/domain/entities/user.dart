import 'package:equatable/equatable.dart';

enum UserRole { staff, manager }

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  bool get isManager => role == UserRole.manager;
  bool get isStaff => role == UserRole.staff;

  @override
  List<Object> get props => [id, name, email, role, createdAt];
}
