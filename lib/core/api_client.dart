import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'config.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 20),
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? apiRequestBaseUrl;

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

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
  }) {
    return _send(() => _client.get(
          buildUri(path, queryParameters),
          headers: buildHeaders(token: token),
        ));
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    String? token,
  }) {
    return _send(() => _client.post(
          buildUri(path),
          headers: buildHeaders(token: token, jsonBody: body != null),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    String? token,
  }) {
    return _send(() => _client.patch(
          buildUri(path),
          headers: buildHeaders(token: token, jsonBody: body != null),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<void> delete(
    String path, {
    String? token,
  }) async {
    await _send(() => _client.delete(
          buildUri(path),
          headers: buildHeaders(token: token),
        ));
  }

  /// POST multipart (tambah barang + foto). [filePath] opsional.
  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    String? filePath,
    String fileField = 'image',
    String? token,
  }) {
    return _sendMultipart('POST', path, fields, filePath, fileField, token);
  }

  /// PATCH multipart (edit barang; foto hanya dikirim jika diganti).
  Future<dynamic> patchMultipart(
    String path, {
    required Map<String, String> fields,
    String? filePath,
    String fileField = 'image',
    String? token,
  }) {
    return _sendMultipart('PATCH', path, fields, filePath, fileField, token);
  }

  Future<dynamic> _sendMultipart(
    String method,
    String path,
    Map<String, String> fields,
    String? filePath,
    String fileField,
    String? token,
  ) {
    return _send(() async {
      final request = http.MultipartRequest(method, buildUri(path))
        ..headers.addAll(buildHeaders(token: token))
        ..fields.addAll(fields);
      if (filePath != null) {
        request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
      }
      final streamed = await _client.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException.network(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } catch (_) {
      throw const ApiException.network(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }

    // Selalu decode sebagai UTF-8 (grade berisi tanda "—").
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response.statusCode, body);
    }
    if (body.trim().isEmpty) return null;

    try {
      return jsonDecode(body);
    } on FormatException {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Respons server tidak valid.',
        rawBody: body,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
