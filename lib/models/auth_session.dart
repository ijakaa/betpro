import 'auth_user.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AuthUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final user = json['user'];
    if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
      throw const FormatException('Stored account session is invalid.');
    }

    return AuthSession(token: token, user: AuthUser.fromJson(user));
  }

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}
