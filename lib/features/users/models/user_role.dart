enum UserRole {
  admin('ADMIN', 'Administrador'),
  reviewer('REVIEWER', 'Revisor'),
  member('MEMBER', 'Miembro');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserRole fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final role in UserRole.values) {
      if (role.apiValue == normalized) {
        return role;
      }
    }
    return UserRole.member;
  }
}
