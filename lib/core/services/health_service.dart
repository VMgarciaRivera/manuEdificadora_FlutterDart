import '../constants/api_constants.dart';
import '../models/health_response.dart';
import '../network/api_client.dart';

class HealthService {
  HealthService(this._apiClient);

  final ApiClient _apiClient;

  Future<HealthResponse> checkHealth() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConstants.health,
      skipAuth: true,
    );
    final data = response.data ?? <String, dynamic>{};
    return HealthResponse.fromJson(data);
  }
}
