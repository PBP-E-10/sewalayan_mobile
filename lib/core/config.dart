const String appName = 'Sewalayan';

const String _envBaseUrl = String.fromEnvironment('BASE_URL');
const String _envLegacyApiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Base URL backend Django REST Framework Sewalayan.
/// Default mengarah ke server PWS; bisa ditimpa saat run/build dengan:
/// --dart-define=BASE_URL=http://10.0.2.2:8000
final String apiBaseUrl = _resolveBaseUrl();

String _resolveBaseUrl() {
  if (_envBaseUrl.trim().isNotEmpty) {
    return _envBaseUrl.trim();
  }
  if (_envLegacyApiBaseUrl.trim().isNotEmpty) {
    return _envLegacyApiBaseUrl.trim();
  }
  return 'https://faeiz-faiza-sewalayan.pws.cs.ui.ac.id';
}