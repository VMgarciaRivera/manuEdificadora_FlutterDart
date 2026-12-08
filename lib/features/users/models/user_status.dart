enum UserStatus {
  active('ACTIVE', 'Activo'),
  inactive('INACTIVE', 'Inactivo'),
  pending('PENDING', 'Pendiente'),
  blocked('BLOCKED', 'Bloqueado');

  const UserStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final status in UserStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return UserStatus.active;
  }
}
