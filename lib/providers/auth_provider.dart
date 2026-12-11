import 'package:flutter/foundation.dart';

import '../models/auth_session.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/auth_session_store.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service, AuthSessionStore? sessionStore})
    : _service = service ?? AuthService(),
      _sessionStore = sessionStore ?? SecureAuthSessionStore();

  final AuthService _service;
  final AuthSessionStore _sessionStore;
  AuthSession? _session;
  bool _loading = false;
  bool _initialized = false;
  String? _error;
  String? _vipError;
  dynamic _vipBetslips;
  bool _loadingVipBetslips = false;

  AuthSession? get session => _session;
  AuthUser? get user => _session?.user;
  String? get token => _session?.token;
  bool get signedIn => _session != null;
  bool get loading => _loading;
  bool get initialized => _initialized;
  String? get error => _error;
  String? get vipError => _vipError;
  dynamic get vipBetslips => _vipBetslips;
  bool get loadingVipBetslips => _loadingVipBetslips;

  Future<void> restoreSession() async {
    if (_initialized) return;
    try {
      _session = await _sessionStore.read();
    } on Exception catch (error) {
      _error = 'Could not restore your saved account: $error';
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> login({required String email, required String password}) async {
    await _authenticate(() => _service.login(email: email, password: password));
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _authenticate(() async {
      await _service.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return _service.login(email: email, password: password);
    });
  }

  Future<void> _authenticate(
    Future<AuthSession> Function() authenticate,
  ) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final session = await authenticate();
      await _sessionStore.write(session);
      _session = session;
    } on Exception catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadVipBetslips() async {
    final currentToken = token;
    if (currentToken == null || _loadingVipBetslips) return;

    _loadingVipBetslips = true;
    _vipError = null;
    notifyListeners();
    try {
      _vipBetslips = await _service.fetchVipBetslips(currentToken);
    } on Exception catch (error) {
      _vipError = error.toString();
    } finally {
      _loadingVipBetslips = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _loading = true;
    _error = null;
    notifyListeners();
    String? revocationError;
    try {
      final currentToken = token;
      if (currentToken != null) {
        try {
          await _service.logout(currentToken);
        } on Exception catch (error) {
          revocationError =
              'Signed out on this device, but server token revocation failed: $error';
        }
      }
      await _sessionStore.clear();
      _session = null;
      _vipBetslips = null;
      _vipError = null;
      _error = revocationError;
    } on Exception catch (error) {
      _error = 'Could not securely clear the saved account: $error';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
