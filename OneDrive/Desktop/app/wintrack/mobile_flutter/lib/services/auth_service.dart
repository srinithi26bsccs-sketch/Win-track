import '../models/user.dart';
import 'api_client.dart';

class AuthResult {
  const AuthResult({required this.token, required this.user});

  final String token;
  final User user;
}

/// Handles authentication API calls and token propagation.
class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      '/api/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    final token = data['token'] as String;
    _client.setAuthToken(token);
    return AuthResult(
      token: token,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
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
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<User> fetchCurrentUser() async {
    final data = await _client.get('/api/auth/me');
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  void logout() {
    _client.setAuthToken(null);
  }
}
