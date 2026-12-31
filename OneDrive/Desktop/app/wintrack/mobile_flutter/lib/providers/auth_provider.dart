import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

/// Reactive authentication and session state controller.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  User? _user;
  String? _token;
  String? _refreshToken;
  String? _devVerificationCode;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  String? get token => _token;
  String? get refreshToken => _refreshToken;
  String? get devVerificationCode => _devVerificationCode;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isEmailVerified => _user?.emailVerified ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _runAuth(() => _authService.login(email: email, password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return _runAuth(
      () => _authService.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
  }

  Future<bool> refreshSession() async {
    final currentRefresh = _refreshToken;
    if (currentRefresh == null || currentRefresh.isEmpty) return false;
    return _runAuth(() => _authService.refreshSession(currentRefresh));
  }

  Future<String?> requestPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _authService.requestPasswordReset(email);
    } catch (error) {
      _errorMessage = _formatError(error);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.verifyEmail(email: email, code: code);
      _devVerificationCode = null;
      return true;
    } catch (error) {
      _errorMessage = _formatError(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resendVerification({required String email}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _devVerificationCode =
          await _authService.resendVerification(email: email);
      return true;
    } catch (error) {
      _errorMessage = _formatError(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final currentRefresh = _refreshToken;
    _user = null;
    _token = null;
    _refreshToken = null;
    _devVerificationCode = null;
    _errorMessage = null;
    notifyListeners();
    await _authService.logout(refreshToken: currentRefresh);
  }

  Future<bool> _runAuth(Future<AuthResult> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await action();
      _user = result.user;
      _token = result.token;
      _refreshToken = result.refreshToken;
      _devVerificationCode = result.devVerificationCode;
      return true;
    } catch (error) {
      _errorMessage = _formatError(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _formatError(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
