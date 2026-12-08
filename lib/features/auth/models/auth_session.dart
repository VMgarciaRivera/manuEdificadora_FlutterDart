import 'dart:convert';

import '../../users/models/user_role.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.userId,
    required this.role,
    required this.email,
    this.expiresAt,
  });

  final String accessToken;
  final String tokenType;
  final String userId;
  final UserRole role;
  final String email;
  final DateTime? expiresAt;

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get canViewUsers =>
      role == UserRole.admin || role == UserRole.reviewer;

  bool get canManageUsers => role == UserRole.admin;

  static AuthSession? fromToken({
    required String accessToken,
    String tokenType = 'Bearer',
    String email = '',
  }) {
    final payload = _decodeJwtPayload(accessToken);
    if (payload == null) return null;

    final userId = payload['sub'] as String?;
    final roleRaw = payload['role'] as String?;
    if (userId == null || userId.isEmpty) return null;

    final expSeconds = (payload['exp'] as num?)?.toInt();
    final expiresAt = expSeconds != null
        ? DateTime.fromMillisecondsSinceEpoch(expSeconds * 1000)
        : null;

    return AuthSession(
      accessToken: accessToken,
      tokenType: tokenType,
      userId: userId,
      role: UserRole.fromApi(roleRaw),
      email: email,
      expiresAt: expiresAt,
    );
  }

  static Map<String, dynamic>? _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final json = jsonDecode(decoded);
      if (json is Map<String, dynamic>) {
        return json;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
