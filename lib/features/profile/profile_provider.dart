import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/api_exception.dart';
import '../../core/models/profile_model.dart';
import 'profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required this._profileService});

  final ProfileService _profileService;

  Profile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  bool _isSessionExpired = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = {};

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingPhoto => _isUploadingPhoto;
  bool get isSessionExpired => _isSessionExpired;
  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => Map.unmodifiable(_fieldErrors);

  Future<void> loadMyProfile(String token) async {
    _isLoading = true;
    _isSessionExpired = false;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      _profile = await _profileService.fetchMyProfile(token: token);
    } on ApiException catch (e) {
      _handleApiError(e);
    } catch (_) {
      _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internetmu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(
    String token, {
    required String bio,
    required String location,
    required String phoneNumber,
  }) async {
    _isSaving = true;
    _isSessionExpired = false;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      _profile = await _profileService.updateMyProfile(
        token: token,
        changes: {
          'bio': bio.trim(),
          'location': location.trim(),
          'phone_number': phoneNumber.trim(),
        },
      );
      return true;
    } on ApiException catch (e) {
      _fieldErrors = _parseFieldErrors(e.rawBody);
      _handleApiError(e);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internetmu.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

    Future<bool> uploadPhoto(
    String token, {
    required List<int> bytes,
    required String filename,
  }) {
    return _runPhotoAction(
      () => _profileService.uploadProfilePicture(
        token: token,
        bytes: bytes,
        filename: filename,
      ),
    );
  }

  Future<bool> removePhoto(String token) {
    return _runPhotoAction(
      () => _profileService.removeProfilePicture(token: token),
    );
  }

  Future<bool> _runPhotoAction(Future<Profile> Function() action) async {
    _isUploadingPhoto = true;
    _isSessionExpired = false;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await action();
      return true;
    } on ApiException catch (e) {
      _handleApiError(e);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal memproses foto profil.';
      return false;
    } finally {
      _isUploadingPhoto = false;
      notifyListeners();
    }
  }

  void clear() {
    _profile = null;
    _isLoading = false;
    _isSaving = false;
    _isSessionExpired = false;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();
  }

  void _handleApiError(ApiException e) {
    if (e.isUnauthorized) {
      _isSessionExpired = true;
      _errorMessage = 'Sesi kamu sudah berakhir. Silakan masuk lagi.';
    } else if (_fieldErrors.isNotEmpty) {
      _errorMessage = 'Periksa kembali data yang kamu isi.';
    } else {
      _errorMessage = e.message;
    }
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
          result[key] = value.first.toString();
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