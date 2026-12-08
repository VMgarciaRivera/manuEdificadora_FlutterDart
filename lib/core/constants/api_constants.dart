class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://users-management-microservice-edificios.onrender.com',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String health = '/health';
  static const String login = '/api/auth/login';
  static const String users = '/api/users';
  static String userById(String id) => '$users/${Uri.encodeComponent(id)}';
  static const String edificios = '/api/edificios';
  static String edificioById(String id) =>
      '$edificios/${Uri.encodeComponent(id)}';
}
