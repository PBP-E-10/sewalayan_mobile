import '../../core/api_client.dart';
import '../../core/models/rental_models.dart';

class OrderService {
  OrderService({required this._apiClient});

  final ApiClient _apiClient;

  static const _base = '/order/api/new/order';

  /// [buyer] true = orders I rented, false = orders on my items.
  /// [status]: all, rented, requested, accepted, paid, picked-up, finished.
  Future<List<RentalOrder>> fetchOrders({
    required String token,
    bool buyer = true,
    String status = 'all',
    String? itemId,
  }) async {
    final decoded = await _apiClient.get(
      '$_base/',
      token: token,
      queryParameters: {
        'buyer': '$buyer',
        'status': status,
        'item_id': ?itemId,
      },
    );
    return [
      for (final entry in decoded as List<dynamic>)
        RentalOrder.fromJson(entry as Map<String, dynamic>),
    ];
  }

  Future<List<RentalOrder>> fetchMine({required String token}) async {
    final results = await Future.wait([
      fetchOrders(token: token, buyer: true),
      fetchOrders(token: token, buyer: false),
    ]);
    return [...results[0], ...results[1]]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<RentalOrder> createOrder({
    required String itemId,
    required DateTime takenAt,
    required DateTime returnedAt,
    required String token,
  }) async {
    // NOTE: the route has no trailing slash: order/create/<int:item_id>
    final decoded = await _apiClient.post(
      '$_base/create/$itemId',
      token: token,
      body: {
        // ISO 8601 UTC with "Z"; Django parses it as an aware datetime.
        'taken_at': takenAt.toUtc().toIso8601String(),
        'returned_at': returnedAt.toUtc().toIso8601String(),
      },
    );
    return RentalOrder.fromJson(decoded as Map<String, dynamic>);
  }

  Future<RentalOrder> accept(String orderId, {required String token}) =>
      _action(orderId, 'accept', token);

  Future<RentalOrder> pay(String orderId, {required String token}) =>
      _action(orderId, 'pay', token);

  Future<RentalOrder> pickUp(String orderId, {required String token}) =>
      _action(orderId, 'pick-up', token);

  Future<RentalOrder> finish(String orderId, {required String token}) =>
      _action(orderId, 'finish', token);

  /// The server deletes the order; nothing to return.
  Future<void> decline(String orderId, {required String token}) async {
    await _apiClient.post('$_base/$orderId/decline/', token: token);
  }

  Future<RentalOrder> _action(
    String orderId,
    String action,
    String token,
  ) async {
    final decoded = await _apiClient.post(
      '$_base/$orderId/$action/',
      token: token,
    );
    return RentalOrder.fromJson(decoded as Map<String, dynamic>);
  }
}
