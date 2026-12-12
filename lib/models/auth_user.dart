class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.plan,
    required this.subscriptionStatus,
    required this.roles,
    required this.permissions,
    required this.accessDetailsAvailable,
  });

  final String id;
  final String name;
  final String email;
  final String? plan;
  final String? subscriptionStatus;
  final List<String> roles;
  final List<String> permissions;
  final bool accessDetailsAvailable;

  bool get isAdmin =>
      roles.any((role) => role.toLowerCase() == 'admin') ||
      permissions.any(
        (permission) => permission.toLowerCase() == 'access admin panel',
      );

  bool get isVip =>
      isAdmin ||
      roles.any((role) => role.toLowerCase() == 'vip') ||
      permissions.any(
        (permission) => permission.toLowerCase() == 'access vip tips',
      ) ||
      (plan?.toLowerCase() == 'vip' &&
          subscriptionStatus?.toLowerCase() == 'active');

  String get accessLevel {
    if (!accessDetailsAvailable) return 'Access not provided';
    if (isAdmin) return 'Admin';
    if (isVip) return 'VIP';
    return 'Free';
  }

  factory AuthUser.fromJson(
    Map<String, dynamic> json, {
    List<String> fallbackRoles = const [],
    List<String> fallbackPermissions = const [],
  }) {
    final roles = _stringList(json['roles']).isNotEmpty
        ? _stringList(json['roles'])
        : fallbackRoles;
    final permissions = _stringList(json['permissions']).isNotEmpty
        ? _stringList(json['permissions'])
        : fallbackPermissions;
    final hasAccessDetails =
        json.containsKey('roles') ||
        json.containsKey('permissions') ||
        json.containsKey('plan') ||
        json.containsKey('subscription_status');

    return AuthUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      plan: json['plan']?.toString(),
      subscriptionStatus: json['subscription_status']?.toString(),
      roles: List.unmodifiable(roles),
      permissions: List.unmodifiable(permissions),
      accessDetailsAvailable:
          hasAccessDetails ||
          fallbackRoles.isNotEmpty ||
          fallbackPermissions.isNotEmpty,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'plan': plan,
    'subscription_status': subscriptionStatus,
    'roles': roles,
    'permissions': permissions,
    'access_details_available': accessDetailsAvailable,
  };

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((item) {
          if (item is Map<String, dynamic>) {
            return item['name']?.toString() ?? '';
          }
          return item.toString();
        })
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
