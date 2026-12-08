import 'user_role.dart';
import 'user_status.dart';

class UpdateUserRequest {
  const UpdateUserRequest({
    required this.name,
    required this.email,
    this.password,
    required this.role,
    required this.status,
  });

  final String name;
  final String email;
  final String? password;
  final UserRole role;
  final UserStatus status;

  Map<String, dynamic> toJson() {
    final trimmedPassword = password?.trim();
    return {
      'name': name.trim(),
      'email': email.trim(),
      if (trimmedPassword != null && trimmedPassword.isNotEmpty)
        'password': trimmedPassword,
      'role': role.apiValue,
      'status': status.apiValue,
    };
  }
}
