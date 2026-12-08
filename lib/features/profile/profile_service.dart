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

  Profile _parseProfile(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons profil tidak dikenali.',
      );
    }
    return Profile.fromJson(decoded);
  }
}