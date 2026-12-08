import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/create_user_request.dart';
import '../models/update_user_request.dart';
import '../models/user_model.dart';

class UserService {
  UserService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<UserModel>> getAll() async {
    final response = await _apiClient.get<List<dynamic>>(ApiConstants.users);
    final rawList = response.data ?? const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(UserModel.fromJson)
        .toList();
  }

  Future<UserModel> getById(String id) async {
    final response =
        await _apiClient.get<Map<String, dynamic>>(ApiConstants.userById(id));
    final data = response.data ?? <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  Future<UserModel> create(CreateUserRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.users,
      data: request.toJson(),
    );
    final data = response.data ?? <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  Future<UserModel> update(String id, UpdateUserRequest request) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      ApiConstants.userById(id),
      data: request.toJson(),
    );
    final data = response.data ?? <String, dynamic>{};
    return UserModel.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete<void>(ApiConstants.userById(id));
  }
}
