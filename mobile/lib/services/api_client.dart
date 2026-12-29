import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

/// Thrown whenever the backend returns a non-2xx status.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thin wrapper around [http] that:
/// - Prefixes every path with [baseUrl]
/// - Attaches a Bearer token when provided
/// - Returns decoded JSON on 2xx
/// - Throws [ApiException] with the backend's `detail` message on any other
///   status code
class ApiClient {
  // ── Base URL ─────────────────────────────────────────────────────────────
  // Real Android device on the same Wi-Fi as the dev machine:
  //   Use the Mac's LAN IP (not 10.0.2.2 which is emulator-only).
  //   Find it with:  ipconfig getifaddr en0
  //
  // static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator only
  static const String baseUrl = 'http://192.168.1.4:8000';
  String? _token;

  /// Update the stored Bearer token (call after login/verify-otp).
  void setToken(String? token) => _token = token;

  // ── Internal helpers ──────────────────────────────────────────────────────

  Map<String, String> _headers({bool auth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    String message;
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      message = body['detail']?.toString() ?? 'Unknown error';
    } catch (_) {
      message = response.reasonPhrase ?? 'Unknown error';
    }
    throw ApiException(statusCode: response.statusCode, message: message);
  }

  // ── Public methods ────────────────────────────────────────────────────────

  Future<http.Response> _executeWithTimeout(
    Future<http.Response> request,
  ) async {
    try {
      return await request.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message:
            "Could not reach the server. Check your connection and try again.",
      );
    }
  }

  Future<dynamic> get(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _executeWithTimeout(
      http.get(uri, headers: _headers(auth: auth)),
    );
    return _handleResponse(response);
  }

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _executeWithTimeout(
      http.post(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    );
    return _handleResponse(response);
  }

  Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _executeWithTimeout(
      http.put(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    );
    return _handleResponse(response);
  }

  Future<dynamic> patch(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _executeWithTimeout(
      http.patch(
        uri,
        headers: _headers(auth: auth),
        body: jsonEncode(body),
      ),
    );
    return _handleResponse(response);
  }

  Future<dynamic> delete(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _executeWithTimeout(
      http.delete(uri, headers: _headers(auth: auth)),
    );
    return _handleResponse(response);
  }
}
