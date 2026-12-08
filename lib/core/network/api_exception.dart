import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;

    if (response != null) {
      final parsedMessage = _extractBackendMessage(response.data);
      if (parsedMessage != null && parsedMessage.isNotEmpty) {
        return ApiException(
          statusCode: statusCode,
          message: parsedMessage,
        );
      }

      return ApiException(
        statusCode: statusCode,
        message: _defaultMessageForStatus(statusCode),
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Tiempo de espera agotado al conectar con el servidor.',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message:
              'No se pudo conectar con el servidor. Verifica la red y que el backend esté activo.',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'La solicitud fue cancelada.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Certificado de seguridad inválido.',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        return const ApiException(
          message: 'Ocurrió un error inesperado de comunicación.',
          isNetworkError: true,
        );
    }
  }

  static String? _extractBackendMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    } else if (data is Map) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Datos de entrada inválidos.';
      case 401:
        return 'Autenticación requerida o token inválido.';
      case 403:
        return 'No tiene permisos para realizar esta operación.';
      case 404:
        return 'El recurso solicitado no fue encontrado.';
      case 409:
        return 'Conflicto con un registro existente.';
      case 500:
        return 'Error interno del servidor.';
      default:
        return 'Error del servidor (HTTP ${statusCode ?? 'desconocido'}).';
    }
  }

  @override
  String toString() => message;
}
