import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/api_exception.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  String? _token;
  String? _username;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = {};

  String? get token => _token;
  String? get username => _username;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => Map.unmodifiable(_fieldErrors);

  Future<void> restoreSession() async {
    _isInitializing = true;
    notifyListeners();
    try {
      _token = await _authService.readSavedToken();
      _username = await _authService.readSavedUsername();
    } catch (_) {
      _token = null;
      _username = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final newToken = await _authService.loginWithToken(
        username: cleanUsername,
        password: password,
      );
      _token = newToken;
      _username = cleanUsername;
      return true;
    } on ApiException catch (e) {
      _errorMessage = _loginErrorMessage(e);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internetmu.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      await _authService.register(
        username: username,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
    } on ApiException catch (e) {
      _fieldErrors = _parseFieldErrors(e.rawBody);
      _errorMessage = _fieldErrors.isNotEmpty
          ? 'Periksa kembali data yang kamu isi.'
          : e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internetmu.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }

    return login(username: username, password: password);
  }

  Future<void> logout() async {
    final currentToken = _token;
    if (currentToken != null) {
      try {
        await _authService.logoutFromServer(currentToken);
      } catch (_) {}
    }
    await _authService.clearSession();
    _token = null;
    _username = null;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();
  }

  Future<void> expireSession() async {
    await _authService.clearSession();
    _token = null;
    _username = null;
    notifyListeners();
  }

  void clearErrors() {
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();
  }

  static String _loginErrorMessage(ApiException e) {
    if (e.isUnauthorized || e.statusCode == 400) {
      return 'Username atau password salah.';
    }
    if (e.isForbidden) {
      return 'Akun ini dinonaktifkan.';
    }
    return e.message;
  }

  static Map<String, String> _parseFieldErrors(String? rawBody) {
    if (rawBody == null || rawBody.trim().isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is! Map<String, dynamic>) {
        return {};
      }
      final result = <String, String>{};
      decoded.forEach((key, value) {
        if (key == 'detail' || key == 'error') {
          return;
        }
        if (value is List && value.isNotEmpty) {
          result[key] = value.join(' ');
        } else if (value is String) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }
}
