import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/edificio_model.dart';
import '../models/edificio_request.dart';

class EdificioService {
  EdificioService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<EdificioModel>> getAll() async {
    final response =
        await _apiClient.get<List<dynamic>>(ApiConstants.edificios);
    final rawList = response.data ?? const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(EdificioModel.fromJson)
        .toList();
  }

  Future<EdificioModel> getById(String id) async {
    final response = await _apiClient
        .get<Map<String, dynamic>>(ApiConstants.edificioById(id));
    final data = response.data ?? <String, dynamic>{};
    return EdificioModel.fromJson(data);
  }

  Future<EdificioModel> create(CreateEdificioRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.edificios,
      data: request.toJson(),
    );
    final data = response.data ?? <String, dynamic>{};
    return EdificioModel.fromJson(data);
  }

  Future<EdificioModel> update(String id, UpdateEdificioRequest request) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      ApiConstants.edificioById(id),
      data: request.toJson(),
    );
    final data = response.data ?? <String, dynamic>{};
    return EdificioModel.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete<void>(ApiConstants.edificioById(id));
  }
}
