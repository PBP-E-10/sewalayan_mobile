import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'config.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String baseUrl;

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final cleanedQuery = <String, String>{
      ...uri.queryParameters,
      for (final entry in queryParameters.entries)
        if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
    };

    return uri.replace(queryParameters: cleanedQuery);
  }

  Map<String, String> buildHeaders({
    String? token,
    bool jsonBody = false,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (jsonBody) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    if (token != null && token.trim().isNotEmpty) {
      headers['Authorization'] = 'Token ${token.trim()}';
    }
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    String? token,
  }) async {
    final response = await _client.get(
      buildUri(path, queryParameters),
      headers: buildHeaders(token: token),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    String? token,
  }) async {
    final response = await _client.post(
      buildUri(path),
      headers: buildHeaders(token: token, jsonBody: body != null),
      body: body == null ? null : jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    String? token,
  }) async {
    final response = await _client.patch(
      buildUri(path),
      headers: buildHeaders(token: token, jsonBody: body != null),
      body: body == null ? null : jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<void> delete(
    String path, {
    String? token,
  }) async {
    final response = await _client.delete(
      buildUri(path),
      headers: buildHeaders(token: token),
    );
    _ensureSuccess(response);
  }

  dynamic _decodeResponse(http.Response response) {
    _ensureSuccess(response);
    if (response.body.trim().isEmpty) {
      return null;
    }
    return jsonDecode(response.body);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    String message = 'Terjadi kesalahan pada server.';
    if (response.body.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          message = decoded['detail']?.toString() ??
              decoded['error']?.toString() ??
              decoded.toString();
        } else {
          message = decoded.toString();
        }
      } catch (_) {
        message = response.body.trim();
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
      rawBody: response.body,
    );
  }

  void dispose() {
    _client.close();
  }
}