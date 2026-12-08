import 'user_role.dart';

class CreateUserRequest {
  const CreateUserRequest({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;

  Map<String, dynamic> toJson() {
    return {
      'id': id.trim(),
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'role': role.apiValue,
    };
  }
}
