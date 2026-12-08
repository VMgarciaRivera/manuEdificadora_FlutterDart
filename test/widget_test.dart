import 'package:flutter_test/flutter_test.dart';

import 'package:projects/core/services/token_storage_service.dart';
import 'package:projects/main.dart';

class _InMemoryTokenStorage extends TokenStorageService {
  String? _token;
  String? _tokenType;
  int? _expiresIn;
  String? _email;

  @override
  Future<void> saveSession({
    required String accessToken,
    required String tokenType,
    required int expiresIn,
    required String email,
  }) async {
    _token = accessToken;
    _tokenType = tokenType;
    _expiresIn = expiresIn;
    _email = email;
  }

  @override
  Future<String?> getAccessToken() async => _token;

  @override
  Future<String?> getTokenType() async => _tokenType;

  @override
  Future<int?> getExpiresIn() async => _expiresIn;

  @override
  Future<String?> getUserEmail() async => _email;

  @override
  Future<void> clearSession() async {
    _token = null;
    _tokenType = null;
    _expiresIn = null;
    _email = null;
  }
}

void main() {
  testWidgets('Shows login screen when no session is stored', (tester) async {
    await tester.pumpWidget(
      UsersManagementApp(tokenStorage: _InMemoryTokenStorage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
  });
}
