import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/models/profile_model.dart';

class ProfileService {
  ProfileService({required this._apiClient});

  final ApiClient _apiClient;

  static const String myProfilePath = '/user/api/me/';

  Future<Profile> fetchMyProfile({required String token}) async {
    final decoded = await _apiClient.get(myProfilePath, token: token);
    return _parseProfile(decoded);
  }

  Future<Profile> updateMyProfile({
    required String token,
    required Map<String, dynamic> changes,
  }) async {
    final decoded = await _apiClient.patch(
      myProfilePath,
      token: token,
      body: changes,
    );
    return _parseProfile(decoded);
  }

    Future<Profile> uploadProfilePicture({
    required String token,
    required List<int> bytes,
    required String filename,
  }) async {
    final request = http.MultipartRequest(
      'PATCH',
      _apiClient.buildUri(myProfilePath),
    )
      ..headers.addAll(_apiClient.buildHeaders(token: token))
      ..files.add(
        http.MultipartFile.fromBytes(
          'profile_picture',
          bytes,
          filename: filename,
        ),
      );

    final http.Response response;
    try {
      final streamed = await request.send().timeout(
            const Duration(seconds: 60),
          );
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        message: 'Gagal mengunggah foto. Periksa koneksi internetmu.',
      );
    }

    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: _extractMessage(body),
        rawBody: body,
      );
    }
    return _parseProfile(jsonDecode(body));
  }

  Future<Profile> removeProfilePicture({required String token}) {
    return updateMyProfile(
      token: token,
      changes: {'profile_picture': null},
    );
  }

  Profile _parseProfile(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons profil tidak dikenali.',
      );
    }
    return Profile.fromJson(decoded);
  }

    static String _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'] ?? decoded['profile_picture'];
        if (detail is List && detail.isNotEmpty) return detail.first.toString();
        if (detail != null) return detail.toString();
      }
    } catch (_) {}
    return 'Gagal mengunggah foto profil.';
  }

}