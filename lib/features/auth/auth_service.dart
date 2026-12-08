import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/api_client.dart';
import '../../core/api_exception.dart';

class AuthService {
  AuthService({
    required this._apiClient,
    FlutterSecureStorage? secureStorage,
  }) : _storage = secureStorage ?? const FlutterSecureStorage();

  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'sewalayan_auth_token';
  static const String _usernameKey = 'sewalayan_auth_username';

  Future<String?> readSavedToken() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return token.trim();
  }

  Future<String?> readSavedUsername() async {
    final username = await _storage.read(key: _usernameKey);
    if (username == null || username.trim().isEmpty) {
      return null;
    }
    return username.trim();
  }

  Future<String> loginWithToken({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();
    final response = await _apiClient.post(
      '/api/v1/auth/token/',
      body: {
        'username': cleanUsername,
        'password': password,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons autentikasi tidak valid.',
      );
    }

    final token = response['token']?.toString().trim() ?? '';
    if (token.isEmpty) {
      throw const ApiException(
        statusCode: 500,
        message: 'Token autentikasi tidak ditemukan pada respons server.',
      );
    }

    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _usernameKey, value: cleanUsername);
    return token;
  }

    Future<void> register({
    required String username,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.post(
      '/user/api/register/',
      body: {
        'username': username.trim(),
        'password1': password,
        'password2': passwordConfirmation,
      },
    );
  }

  Future<void> logoutFromServer(String token) async {
    await _apiClient.post('/user/api/logout/', token: token);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _usernameKey);
  }
}