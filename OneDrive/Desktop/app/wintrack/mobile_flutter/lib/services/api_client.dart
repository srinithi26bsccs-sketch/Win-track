/// Structured error thrown by [ApiClient] implementations.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// Transport-agnostic JSON client contract for WinTrack services.
abstract class ApiClient {
  void setAuthToken(String? token);

  Future<Map<String, dynamic>> get(String path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  });

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  });

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  });

  Future<void> delete(String path);
}

/// Default in-memory stub client used until HTTP transport is wired.
class InMemoryApiClient implements ApiClient {
  String? _token;
  final List<Map<String, dynamic>> _achievements = [];
  Map<String, dynamic> _profile = {
    'userId': 'local-user',
    'roleType': 'student',
    'headline': '',
    'organization': '',
    'departmentOrRole': '',
    'location': '',
    'bio': '',
    'graduationOrExperience': '',
  };

  @override
  void setAuthToken(String? token) {
    _token = token;
  }

  @override
  Future<Map<String, dynamic>> get(String path) async {
    if (path == '/api/profiles/me') {
      return {'profile': Map<String, dynamic>.from(_profile)};
    }
    if (path == '/api/achievements') {
      return {'items': List<Map<String, dynamic>>.from(_achievements)};
    }
    if (path == '/api/auth/me') {
      if (_token == null) {
        throw const ApiException(
          statusCode: 401,
          code: 'UNAUTHORIZED',
          message: 'Not signed in.',
        );
      }
      return {
        'user': {
          'id': 'local-user',
          'name': 'WinTrack User',
          'email': 'user@wintrack.local',
        },
      };
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final payload = body ?? const <String, dynamic>{};
    if (path == '/api/auth/login' ||
        path == '/api/auth/register' ||
        path == '/api/auth/refresh') {
      return {
        'token': 'local-dev-token',
        'refreshToken': 'local-dev-refresh-token',
        'user': {
          'id': 'local-user',
          'name': payload['name'] ?? 'WinTrack User',
          'email': payload['email'] ?? 'user@wintrack.local',
          'emailVerified': path != '/api/auth/register',
        },
        if (path == '/api/auth/register') 'devVerificationCode': '123456',
      };
    }
    if (path == '/api/auth/logout') {
      return {'loggedOut': true};
    }
    if (path == '/api/auth/forgot-password') {
      return {
        'sent': true,
        'message':
            'If an account exists for that email, password reset instructions have been sent.',
      };
    }
    if (path == '/api/auth/verify-email') {
      return {
        'verified': true,
        'user': {
          'id': 'local-user',
          'name': 'WinTrack User',
          'email': payload['email'] ?? 'user@wintrack.local',
          'emailVerified': true,
        },
      };
    }
    if (path == '/api/auth/resend-verification') {
      return {'sent': true, 'devVerificationCode': '123456'};
    }
    if (path == '/api/achievements') {
      final now = DateTime.now().toIso8601String();
      final item = {
        'id': 'ach-${_achievements.length + 1}',
        'ownerId': 'local-user',
        'skills': const <String>[],
        'evidenceReferences': const <String>[],
        'createdAt': now,
        'updatedAt': now,
        ...payload,
      };
      _achievements.insert(0, item);
      return {'item': item};
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    if (path == '/api/profiles/me') {
      _profile = {
        ..._profile,
        ...(body ?? const <String, dynamic>{}),
      };
      return {'profile': Map<String, dynamic>.from(_profile)};
    }
    return {};
  }

  @override
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final id = path.split('/').last;
    final idx = _achievements.indexWhere((item) => item['id'] == id);
    if (idx != -1) {
      final updated = {
        ..._achievements[idx],
        ...(body ?? const <String, dynamic>{}),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      _achievements[idx] = updated;
      return {'item': updated};
    }
    return {'item': body ?? const <String, dynamic>{}};
  }

  @override
  Future<void> delete(String path) async {
    final id = path.split('/').last;
    _achievements.removeWhere((item) => item['id'] == id);
  }
}
