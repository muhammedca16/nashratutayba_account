enum UserRole {
  admin,
  manager,
  viewer;

  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.viewer:
        return 'Viewer';
    }
  }
}
