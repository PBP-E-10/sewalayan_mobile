import 'dart:convert';

class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.rawBody,
    this.fieldErrors = const {},
  });

  /// Gagal sebelum mendapat respons server (offline, timeout).
  const ApiException.network(String message)
    : this(statusCode: networkErrorCode, message: message);

  static const int networkErrorCode = 0;

  final int statusCode;
  final String message;
  final String? rawBody;

  /// Error per field dari DRF, mis. {'price_per_day': 'Harga sewa harus ...'}.
  final Map<String, String> fieldErrors;

  bool get isNetworkError => statusCode == networkErrorCode;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  /// Membaca body error DRF:
  ///   {"detail": "..."}                      -> pesan umum
  ///   {"non_field_errors": ["..."]}          -> pesan umum
  ///   {"name": ["..."], "price_per_day": []} -> error per field
  factory ApiException.fromResponse(int statusCode, String body) {
    var message = 'Terjadi kesalahan pada server (kode $statusCode).';
    final fieldErrors = <String, String>{};

    if (body.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          String? general;
          decoded.forEach((key, value) {
            final text = _flatten(value);
            if (text.isEmpty) return;
            if (key == 'detail' ||
                key == 'non_field_errors' ||
                key == 'error') {
              general = text;
            } else {
              fieldErrors[key] = text;
            }
          });
          if (general != null) {
            message = general!;
          } else if (fieldErrors.isNotEmpty) {
            message = 'Periksa kembali isian formulir.';
          }
        }
      } on FormatException {
        // Bukan JSON (mis. halaman error HTML): pakai pesan umum.
      }
    }

    return ApiException(
      statusCode: statusCode,
      message: message,
      rawBody: body,
      fieldErrors: fieldErrors,
    );
  }

  static String _flatten(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).join(' ');
    return value?.toString() ?? '';
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
