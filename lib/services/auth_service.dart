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
    String? csrfCookiePath,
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
             defaultValue: '/api/v1/login',
           ),
       _logoutPath =
           logoutPath ??
           const String.fromEnvironment(
             'BETPRO_API_LOGOUT_PATH',
             defaultValue: '/api/v1/logout',
           ),
       _csrfCookiePath =
           csrfCookiePath ??
           const String.fromEnvironment(
             'BETPRO_CSRF_COOKIE_PATH',
             defaultValue: '/sanctum/csrf-cookie',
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
  final String _csrfCookiePath;
  final String _vipBetslipsPath;
  final Map<String, String> _cookies = {};

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _postJson(_registerPath, {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    });

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Registration failed.'),
      );
    }
    if (response.body.isNotEmpty) {
      final decoded = _decodeJson(response.body, 'Registration');
      if (decoded is Map<String, dynamic>) {
        final validationMessage = _validationMessage(decoded);
        if (validationMessage != null) {
          throw AuthServiceException(validationMessage);
        }
      }
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _postJson(_loginPath, {
      'email': email.trim().toLowerCase(),
      'password': password,
    });

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(_responseMessage(response, 'Login failed.'));
    }

    final decoded = _decodeJson(response.body, 'Login');
    if (decoded is! Map<String, dynamic>) {
      throw const AuthServiceException('The login response is invalid.');
    }
    final validationMessage = _validationMessage(decoded);
    if (validationMessage != null) {
      throw AuthServiceException(validationMessage);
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
    final response = await _sendWithRedirects(
      'GET',
      Uri.parse(_baseUrl).resolve(_vipBetslipsPath),
      {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Could not load VIP bet slips.'),
      );
    }
    return _decodeJson(response.body, 'VIP bet slips');
  }

  Future<void> logout(String token) async {
    final response = await _postJson(
      _logoutPath,
      const {},
      extraHeaders: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Could not revoke the server token.'),
      );
    }
  }

  Future<http.Response> _postJson(
    String path,
    Map<String, dynamic> body, {
    Map<String, String> extraHeaders = const {},
  }) async {
    final uri = Uri.parse(_baseUrl).resolve(path);
    final isWebRoute = !_isApiPath(uri.path);
    if (isWebRoute) await _fetchCsrfCookie();

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (isWebRoute) {
      headers['X-Inertia'] = 'true';
      headers['X-Requested-With'] = 'XMLHttpRequest';
    }
    headers.addAll(extraHeaders);

    final cookie = _cookieHeader;
    if (cookie.isNotEmpty) headers['Cookie'] = cookie;
    final csrf = _csrfToken;
    if (isWebRoute && csrf != null) headers['X-XSRF-TOKEN'] = csrf;

    return _sendWithRedirects('POST', uri, headers, body: jsonEncode(body));
  }

  Future<void> _fetchCsrfCookie() async {
    final uri = Uri.parse(_baseUrl).resolve(_csrfCookiePath);
    final response = await _sendWithRedirects('GET', uri, {
      'Accept': 'application/json',
    });
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthServiceException(
        _responseMessage(response, 'Could not initialize a secure login.'),
      );
    }
    if (_csrfToken == null || _cookieHeader.isEmpty) {
      throw const AuthServiceException(
        'The CSRF endpoint did not set the session and XSRF cookies.',
      );
    }
  }

  Future<http.Response> _sendWithRedirects(
    String method,
    Uri uri,
    Map<String, String> headers, {
    String? body,
  }) async {
    var currentMethod = method;
    var currentUri = uri;
    var currentBody = body;
    var currentHeaders = Map<String, String>.from(headers);

    for (var redirectCount = 0; redirectCount <= 5; redirectCount++) {
      final request = http.Request(currentMethod, currentUri)
        ..followRedirects = false
        ..headers.addAll(currentHeaders);
      if (currentBody != null) request.body = currentBody;

      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamed);
      _updateCookies(response.headers['set-cookie']);

      if (response.statusCode < 300 || response.statusCode >= 400) {
        return response;
      }

      final location = response.headers['location'];
      if (location == null) return response;
      final nextUri = currentUri.resolve(location);
      if (!_sameOrigin(uri, nextUri)) {
        throw const AuthServiceException(
          'The authentication redirect left the 247SureBets website.',
        );
      }
      if (redirectCount == 5) {
        throw const AuthServiceException(
          'The authentication request redirected too many times.',
        );
      }

      if (response.statusCode == 303 ||
          ((response.statusCode == 301 || response.statusCode == 302) &&
              currentMethod == 'POST')) {
        currentMethod = 'GET';
        currentBody = null;
        currentHeaders.remove('Content-Type');
      }
      currentUri = nextUri;
      currentHeaders.remove('Cookie');
      currentHeaders.remove('X-XSRF-TOKEN');
      final cookie = _cookieHeader;
      if (cookie.isNotEmpty) currentHeaders['Cookie'] = cookie;
      final csrf = _csrfToken;
      if (csrf != null) currentHeaders['X-XSRF-TOKEN'] = csrf;
    }

    throw const AuthServiceException('The authentication request failed.');
  }

  void _updateCookies(String? setCookieHeader) {
    if (setCookieHeader == null || setCookieHeader.isEmpty) return;
    final entries = setCookieHeader.split(RegExp(r',(?=\s*[A-Za-z0-9_-]+=)'));
    for (final entry in entries) {
      final cookie = entry.split(';').first.trim();
      final separator = cookie.indexOf('=');
      if (separator <= 0) continue;

      final name = cookie.substring(0, separator);
      final value = cookie.substring(separator + 1);
      if (value.isEmpty || entry.toLowerCase().contains('max-age=0')) {
        _cookies.remove(name);
      } else {
        _cookies[name] = value;
      }
    }
  }

  String get _cookieHeader => _cookies.entries
      .map((cookie) => '${cookie.key}=${cookie.value}')
      .join('; ');

  String? get _csrfToken {
    final value = _cookies['XSRF-TOKEN'];
    if (value == null) return null;
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return value;
    }
  }

  bool _isApiPath(String path) => path.startsWith('/api/');

  bool _sameOrigin(Uri first, Uri second) =>
      first.scheme == second.scheme &&
      first.host == second.host &&
      first.port == second.port;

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

  String? _validationMessage(Map<String, dynamic> response) {
    final props = response['props'];
    final nestedErrors = props is Map<String, dynamic> ? props['errors'] : null;
    final errors = nestedErrors ?? response['errors'];
    if (errors is! Map<String, dynamic>) return null;

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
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
