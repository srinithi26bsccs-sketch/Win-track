import 'dart:convert';
import 'dart:io';

import 'api_client.dart';

/// Real HTTP transport using `dart:io` [HttpClient] for Android and desktop.
class IoHttpApiClient implements ApiClient {
  IoHttpApiClient({required this.baseUrl}) : _http = HttpClient();

  final String baseUrl;
  final HttpClient _http;
  String? _token;

  @override
  void setAuthToken(String? token) {
    _token = token;
  }

  @override
  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', path, body: body);

  @override
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', path, body: body);

  @override
  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = await _http.openUrl(method, uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (_token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
    }
    if (body != null) {
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      request.write(jsonEncode(body));
    }

    final response = await request.close();
    final raw = await response.transform(utf8.decoder).join();
    final decoded = raw.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      final err = decoded['error'] as Map<String, dynamic>?;
      throw ApiException(
        statusCode: response.statusCode,
        code: (err?['code'] as String?) ?? 'REQUEST_FAILED',
        message: (err?['message'] as String?) ?? 'Request failed.',
      );
    }

    return decoded;
  }
}

ApiClient createPlatformHttpApiClient(String baseUrl) =>
    IoHttpApiClient(baseUrl: baseUrl);
