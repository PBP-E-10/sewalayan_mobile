import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import 'item_model.dart';

class ItemService {
  ItemService({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<Item>> fetchItems({String? token}) async {
    final decoded = await _apiClient.get('/api/v1/items/', token: token);

    final List<dynamic> rawList;
    if (decoded is List<dynamic>) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded['results'] is List<dynamic>) {
      rawList = decoded['results'] as List<dynamic>;
    } else {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons daftar barang tidak dikenali.',
      );
    }

    final List<Item> items = [];
    for (final entry in rawList) {
      if (entry is Map<String, dynamic>) {
        items.add(Item.fromJson(entry));
      }
    }
    return items;
  }

  Future<Item> fetchItemDetail({required String id, String? token}) async {
    final decoded = await _apiClient.get('/api/v1/items/$id/', token: token);

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons detail barang tidak dikenali.',
      );
    }

    return Item.fromJson(decoded);
  }

  Future<void> deleteItem({required String id, String? token}) async {
    await _apiClient.delete('/api/v1/items/$id/', token: token);
  }
}
