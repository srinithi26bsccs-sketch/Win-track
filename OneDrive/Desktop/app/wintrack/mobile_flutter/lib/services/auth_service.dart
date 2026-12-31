import '../models/user.dart';
import 'api_client.dart';

class AuthResult {
  const AuthResult({
    required this.token,
    required this.user,
    this.refreshToken,
    this.devVerificationCode,
  });

  final String token;
  final String? refreshToken;
  final User user;
  final String? devVerificationCode;
}

/// Handles authentication, registration, sessions, and password reset calls.
class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final data = await _client.post(
      '/api/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );
    final token = data['token'] as String;
    _client.setAuthToken(token);
    return AuthResult(
      token: token,
      refreshToken: data['refreshToken'] as String?,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
      devVerificationCode: data['devVerificationCode'] as String?,
    );
  }

  Future<User> verifyEmail({
    required String email,
    required String code,
  }) async {
    final data = await _client.post(
      '/api/auth/verify-email',
      body: {'email': email, 'code': code},
    );
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<String?> resendVerification({required String email}) async {
    final data = await _client.post(
      '/api/auth/resend-verification',
      body: {'email': email},
    );
    return data['devVerificationCode'] as String?;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      '/api/auth/login',
      body: {'email': email, 'password': password},
    );
    final token = data['token'] as String;
    _client.setAuthToken(token);
    return AuthResult(
      token: token,
      refreshToken: data['refreshToken'] as String?,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthResult> refreshSession(String refreshToken) async {
    final data = await _client.post(
      '/api/auth/refresh',
      body: {'refreshToken': refreshToken},
    );
    final token = data['token'] as String;
    _client.setAuthToken(token);
    return AuthResult(
      token: token,
      refreshToken: data['refreshToken'] as String?,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<String> requestPasswordReset(String email) async {
    final data = await _client.post(
      '/api/auth/forgot-password',
      body: {'email': email},
    );
    return (data['message'] as String?) ??
        'If an account exists for that email, password reset instructions have been sent.';
  }

  Future<User> fetchCurrentUser() async {
    final data = await _client.get('/api/auth/me');
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout({String? refreshToken}) async {
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _client.post(
          '/api/auth/logout',
          body: {'refreshToken': refreshToken},
        );
      }
    } finally {
      _client.setAuthToken(null);
    }
  }
}
