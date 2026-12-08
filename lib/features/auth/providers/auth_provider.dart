import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/services/token_storage_service.dart';
import '../../users/models/create_user_request.dart';
import '../../users/models/user_role.dart';
import '../models/auth_session.dart';
import '../models/login_request.dart';
import '../services/auth_service.dart';

enum AuthStatus {
  initializing,
  authenticated,
  unauthenticated,
}

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._tokenStorage,
  });

  final AuthService _authService;
  final TokenStorageService _tokenStorage;

  AuthStatus _status = AuthStatus.initializing;
  AuthSession? _session;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _session != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  UserRole? get currentRole => _session?.role;
  bool get canViewUsers => _session?.canViewUsers ?? false;
  bool get canManageUsers => _session?.canManageUsers ?? false;

  Future<void> checkSession() async {
    _status = AuthStatus.initializing;
    notifyListeners();

    try {
      final token = await _tokenStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        _session = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      final tokenType = await _tokenStorage.getTokenType() ?? 'Bearer';
      final email = await _tokenStorage.getUserEmail() ?? '';

      final restored = AuthSession.fromToken(
        accessToken: token,
        tokenType: tokenType,
        email: email,
      );

      if (restored == null || restored.isExpired) {
        await _tokenStorage.clearSession();
        _session = null;
        _status = AuthStatus.unauthenticated;
        if (restored != null && restored.isExpired) {
          _infoMessage = 'Tu sesión expiró. Inicia sesión nuevamente.';
        }
      } else {
        _session = restored;
        _status = AuthStatus.authenticated;
      }
    } catch (_) {
      await _tokenStorage.clearSession();
      _session = null;
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        LoginRequest(email: email, password: password),
      );

      final parsedSession = AuthSession.fromToken(
        accessToken: response.accessToken,
        tokenType: response.tokenType,
        email: email.trim(),
      );

      if (parsedSession == null) {
        _errorMessage = 'El token recibido del servidor no es válido.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _tokenStorage.saveSession(
        accessToken: response.accessToken,
        tokenType: response.tokenType,
        expiresIn: response.expiresIn,
        email: email.trim(),
      );

      _session = parsedSession;
      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo iniciar sesión. Intenta nuevamente.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(CreateUserRequest request) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(request);
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar el registro.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    _session = null;
    _errorMessage = null;
    _infoMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> handleUnauthorized() async {
    if (_status != AuthStatus.authenticated) return;
    await _tokenStorage.clearSession();
    _session = null;
    _status = AuthStatus.unauthenticated;
    _infoMessage = 'Tu sesión ha expirado o el token dejó de ser válido.';
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _infoMessage = null;
  }
}
