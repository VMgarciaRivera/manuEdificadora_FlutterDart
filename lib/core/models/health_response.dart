class HealthResponse {
  const HealthResponse({
    required this.status,
    required this.name,
    required this.version,
  });

  final String status;
  final String name;
  final String version;

  bool get isUp => status.toUpperCase() == 'UP';

  factory HealthResponse.fromJson(Map<String, dynamic> json) {
    return HealthResponse(
      status: json['status'] as String? ?? 'UNKNOWN',
      name: json['name'] as String? ?? '',
      version: json['version'] as String? ?? '',
    );
  }
}
