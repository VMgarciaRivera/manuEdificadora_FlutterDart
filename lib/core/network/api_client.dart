import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../services/token_storage_service.dart';
import 'api_exception.dart';

typedef UnauthorizedCallback = Future<void> Function();

class ApiClient {
  ApiClient({
    required this._tokenStorage,
    String? baseUrl,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    _setupInterceptors();
  }

  static const String skipAuthExtraKey = 'skipAuth';

  final TokenStorageService _tokenStorage;
  final Dio _dio;
  UnauthorizedCallback? onUnauthorized;
  bool _handlingUnauthorized = false;

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final skipAuth = options.extra[skipAuthExtraKey] == true;
          if (!skipAuth) {
            final token = await _tokenStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final skipAuth = error.requestOptions.extra[skipAuthExtraKey] == true;
          if (statusCode == 401 && !skipAuth && onUnauthorized != null) {
            if (!_handlingUnauthorized) {
              _handlingUnauthorized = true;
              try {
                await onUnauthorized!.call();
              } finally {
                _handlingUnauthorized = false;
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    return _execute(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {skipAuthExtraKey: skipAuth}),
      ),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    bool skipAuth = false,
  }) async {
    return _execute(
      () => _dio.post<T>(
        path,
        data: data,
        options: Options(extra: {skipAuthExtraKey: skipAuth}),
      ),
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    bool skipAuth = false,
  }) async {
    return _execute(
      () => _dio.put<T>(
        path,
        data: data,
        options: Options(extra: {skipAuthExtraKey: skipAuth}),
      ),
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    bool skipAuth = false,
  }) async {
    return _execute(
      () => _dio.delete<T>(
        path,
        options: Options(extra: {skipAuthExtraKey: skipAuth}),
      ),
    );
  }

  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } catch (_) {
      throw const ApiException(
        message: 'Ocurrió un error inesperado al procesar la solicitud.',
      );
    }
  }
}
