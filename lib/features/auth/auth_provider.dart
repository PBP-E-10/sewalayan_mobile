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

  String? get token => _token;
  String? get username => _username;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  String? get errorMessage => _errorMessage;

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
    notifyListeners();

    try {
      final newToken = await _authService.loginWithToken(
        username: cleanUsername,
        password: password,
      );
      _token = newToken;
      _username = cleanUsername;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
       _errorMessage = (e.isUnauthorized || e.statusCode == 400)
          ? 'Username atau password salah.'
          : e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal terhubung ke server: $e';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _username = null;
    _errorMessage = null;
    notifyListeners();
    await _authService.clearSession();
  }
}
