import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../users/models/create_user_request.dart';
import '../../users/models/user_model.dart';
import '../models/auth_response.dart';
import '../models/login_request.dart';

class AuthService {
  AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: request.toJson(),
      skipAuth: true,
    );
    final data = response.data ?? <String, dynamic>{};
    return AuthResponse.fromJson(data);
  }

  Future<UserModel> register(CreateUserRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.users,
      data: request.toJson(),
      skipAuth: true,
    );
    final data = response.data ?? <String, dynamic>{};
    return UserModel.fromJson(data);
  }
}
