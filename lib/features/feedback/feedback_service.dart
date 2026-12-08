import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/models/feedback_order.dart';
import '../../core/models/report.dart';
import '../../core/models/review.dart';

/// Pemanggilan web service Django REST Framework untuk modul Review & Report.
/// Endpoint ada di review/api_urls.py (prefix /review/api/).
class FeedbackService {
  FeedbackService({required this._apiClient});

  final ApiClient _apiClient;

  static const String _base = '/review/api';
  static const String _orderBase = '/order/api/new/order/';

  // ---------- Ulasan ----------

  /// `GET /review/api/reviews/?item=<id>` atau `?mine=1`
  Future<List<Review>> fetchReviews({
    String? token,
    String? itemId,
    bool mine = false,
  }) async {
    final decoded = await _apiClient.get(
      '$_base/reviews/',
      token: token,
      queryParameters: {
        'item': ?itemId,
        if (mine) 'mine': '1',
      },
    );
    return _asList(decoded).map(Review.fromJson).toList();
  }

  /// `POST /review/api/reviews/order/<uuid>/` (tulis) atau `PATCH` (ubah).
  Future<Review> saveReview({
    required String token,
    required String orderId,
    required int rating,
    required String comment,
    required bool isEdit,
  }) async {
    final path = '$_base/reviews/order/$orderId/';
    final body = {'rating': rating, 'comment': comment};
    final decoded = isEdit
        ? await _apiClient.patch(path, body: body, token: token)
        : await _apiClient.post(path, body: body, token: token);
    return Review.fromJson(_asMap(decoded));
  }

  /// `DELETE /review/api/reviews/<id>/` (hanya penulis ulasan).
  Future<void> deleteReview({required String token, required int reviewId}) {
    return _apiClient.delete('$_base/reviews/$reviewId/', token: token);
  }

  // ---------- Laporan ----------

  /// GET /review/api/reports/ (laporan milik user yang login).
  Future<List<Report>> fetchMyReports({required String token}) async {
    final decoded = await _apiClient.get('$_base/reports/', token: token);
    return _asList(decoded).map(Report.fromJson).toList();
  }

  /// `POST /review/api/reports/order/<uuid>/`
  Future<Report> createReport({
    required String token,
    required String orderId,
    required String reason,
    required String description,
  }) async {
    final decoded = await _apiClient.post(
      '$_base/reports/order/$orderId/',
      token: token,
      body: {'reason': reason, 'description': description},
    );
    return Report.fromJson(_asMap(decoded));
  }

  // ---------- Order (dibaca saja, endpoint milik modul Rental) ----------

  /// `GET /order/api/new/order/?buyer=true|false&status=...`
  Future<List<FeedbackOrder>> fetchOrders({
    required String token,
    bool asBuyer = true,
    String status = 'all',
  }) async {
    final decoded = await _apiClient.get(
      _orderBase,
      token: token,
      queryParameters: {
        'buyer': asBuyer ? 'true' : 'false',
        'status': status,
      },
    );
    return _asList(decoded).map(FeedbackOrder.fromJson).toList();
  }

  // ---------- Helper JSON ----------

  List<Map<String, dynamic>> _asList(dynamic decoded) {
    final raw = decoded is Map<String, dynamic> ? decoded['results'] : decoded;
    if (raw is! List) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons dari server tidak dikenali.',
      );
    }
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  Map<String, dynamic> _asMap(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons dari server tidak dikenali.',
      );
    }
    return decoded;
  }
}

/// Pesan error yang ramah untuk ditampilkan di UI.
String feedbackErrorMessage(Object error) {
  if (error is ApiException) {
    if (error.isUnauthorized || error.isForbidden) {
      return error.message.isNotEmpty
          ? error.message
          : 'Sesi kamu habis, silakan masuk lagi.';
    }
    return error.message;
  }
  return 'Gagal terhubung ke server. Cek koneksi internetmu.';
}
