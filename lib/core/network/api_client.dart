import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNetworkError => statusCode == null;

  @override
  String toString() => message;
}

class ApiClient {
  static String get defaultBaseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.isNotEmpty) return defined;
    return 'https://clause-unpinned-wikipedia.ngrok-free.dev';
  }

  final String baseUrl;
  final http.Client _http;
  String? _token;

  ApiClient({String? baseUrl, http.Client? httpClient})
      : baseUrl = (baseUrl ?? defaultBaseUrl).replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client();

  String? get token => _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers({bool jsonBody = false}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String?>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$cleanPath');
    if (query == null) return uri;
    final filtered = <String, String>{
      for (final e in query.entries)
        if (e.value != null && e.value!.isNotEmpty) e.key: e.value!,
    };
    return filtered.isEmpty ? uri : uri.replace(queryParameters: filtered);
  }

  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    return _send(() => _http.get(_uri(path, query), headers: _headers()));
  }

  Future<dynamic> post(String path, {Object? body}) async {
    return _send(
      () => _http.post(
        _uri(path),
        headers: _headers(jsonBody: true),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> put(String path, {Object? body}) async {
    return _send(
      () => _http.put(
        _uri(path),
        headers: _headers(jsonBody: true),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    return _send(
      () => _http.patch(
        _uri(path),
        headers: _headers(jsonBody: body != null),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> delete(String path) async {
    return _send(() => _http.delete(_uri(path), headers: _headers()));
  }

  Future<Uint8List> getBytes(String path, {Map<String, String?>? query}) async {
    try {
      final response = await _http
          .get(_uri(path, query), headers: _headers())
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } catch (_) {
      throw const ApiException(
        'Unable to connect to server. Check your network or backend URL.',
      );
    }
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return null;
        return jsonDecode(response.body);
      }
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid response format from server.');
    } catch (_) {
      throw const ApiException(
        'Unable to connect to server. Check your network or backend URL.',
      );
    }
  }

  String _extractErrorMessage(http.Response response) {
    try {
      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final msg = decoded['message'] ?? decoded['error'] ?? decoded['detail'];
          if (msg is String && msg.trim().isNotEmpty) {
            return msg.trim();
          }
        }
      }
    } catch (_) {
      // Ignore JSON parse errors on error bodies
    }

    return switch (response.statusCode) {
      400 => 'Invalid request. Please check your input.',
      401 => 'Invalid credentials or session expired.',
      403 => 'You do not have permission for this action.',
      404 => 'Requested resource was not found.',
      409 => 'Conflict with existing data.',
      >= 500 => 'Server error (${response.statusCode}). Please try again.',
      _ => 'Request failed (${response.statusCode}).',
    };
  }
}
