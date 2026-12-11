import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';
import '../models/auth_user.dart';

class AuthService {
  AuthService({
    http.Client? client,
    String? baseUrl,
    String? registerPath,
    String? loginPath,
    String? logoutPath,
    String? vipBetslipsPath,
  }) : _client = client ?? http.Client(),
       _baseUrl =
           baseUrl ??
           const String.fromEnvironment(
             'BETPRO_API_BASE_URL',
             defaultValue: 'https://247surebets.com',
           ),
       _registerPath =
           registerPath ??
           const String.fromEnvironment(
             'BETPRO_REGISTER_PATH',
             defaultValue: '/register',
           ),
       _loginPath =
           loginPath ??
           const String.fromEnvironment(
             'BETPRO_API_LOGIN_PATH',
             defaultValue: '/login',
           ),
       _logoutPath =
           logoutPath ??
           const String.fromEnvironment(
             'BETPRO_API_LOGOUT_PATH',
             defaultValue: '/api/v1/logout',
           ),
       _vipBetslipsPath =
           vipBetslipsPath ??
           const String.fromEnvironment(
             'BETPRO_VIP_BETSLIPS_PATH',
             defaultValue: '/api/v1/vip/betslips',
           );

  final http.Client _client;
  final String _baseUrl;
  final String _registerPath;
  final String _loginPath;
  final String _logoutPath;
  final String _vipBetslipsPath;

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _client
        .post(
          Uri.parse(_baseUrl).resolve(_registerPath),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'name': name.trim(),
            'email': email.trim().toLowerCase(),
            'password': password,
            'password_confirmation': passwordConfirmation,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Registration failed.'),
      );
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _client
        .post(
          Uri.parse(_baseUrl).resolve(_loginPath),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim().toLowerCase(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(_responseMessage(response, 'Login failed.'));
    }

    final decoded = _decodeJson(response.body, 'Login');
    if (decoded is! Map<String, dynamic>) {
      throw const AuthServiceException('The login response is invalid.');
    }

    final props = decoded['props'];
    final flash = props is Map<String, dynamic> ? props['flash'] : null;
    final auth = props is Map<String, dynamic> ? props['auth'] : null;
    final token =
        decoded['token'] ??
        decoded['api_token'] ??
        (flash is Map<String, dynamic> ? flash['api_token'] : null);
    if (token is! String || token.isEmpty) {
      throw const AuthServiceException(
        'The login response did not include an API token.',
      );
    }

    final userValue =
        decoded['user'] ?? (auth is Map<String, dynamic> ? auth['user'] : null);
    final roles = auth is Map<String, dynamic> ? auth['roles'] : null;
    final permissions = auth is Map<String, dynamic>
        ? auth['permissions']
        : null;
    final user = userValue is Map<String, dynamic>
        ? AuthUser.fromJson(
            userValue,
            fallbackRoles: _stringList(roles),
            fallbackPermissions: _stringList(permissions),
          )
        : AuthUser(
            id: '',
            name: '',
            email: email.trim().toLowerCase(),
            plan: null,
            subscriptionStatus: null,
            roles: [],
            permissions: [],
            accessDetailsAvailable: false,
          );

    return AuthSession(token: token, user: user);
  }

  Future<dynamic> fetchVipBetslips(String token) async {
    final response = await _client
        .get(
          Uri.parse(_baseUrl).resolve(_vipBetslipsPath),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Could not load VIP bet slips.'),
      );
    }
    return _decodeJson(response.body, 'VIP bet slips');
  }

  Future<void> logout(String token) async {
    final response = await _client
        .post(
          Uri.parse(_baseUrl).resolve(_logoutPath),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Could not revoke the server token.'),
      );
    }
  }

  dynamic _decodeJson(String body, String operation) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw AuthServiceException('The $operation response is invalid JSON.');
    }
  }

  String _responseMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
        final errors = decoded['errors'];
        if (errors is Map<String, dynamic>) {
          for (final value in errors.values) {
            if (value is List && value.isNotEmpty) {
              return value.first.toString();
            }
          }
        }
      }
    } on FormatException {
      return '$fallback (HTTP ${response.statusCode}).';
    }
    return '$fallback (HTTP ${response.statusCode}).';
  }

  List<String> _stringList(dynamic value) {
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

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
