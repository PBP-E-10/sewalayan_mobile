import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import 'item_model.dart';
import 'item_form_data.dart';

class ItemService {
  ItemService({required this._apiClient});

  final ApiClient _apiClient;

  Future<List<Item>> fetchItems({
    String? token,
    String query = '',
    int? categoryId,
    bool mine = false,
  }) async {
    final decoded = await _apiClient.get(
      '/api/v1/items/',
      token: token,
      queryParameters: {
        'q': query,
        if (categoryId != null) 'category': '$categoryId',
        if (mine) 'owner': 'me',
      },
    );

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

  Future<List<ItemCategory>> fetchCategories() async {
    final decoded = await _apiClient.get('/api/v1/categories/');
    if (decoded is! List) {
      throw const ApiException(
        statusCode: 500,
        message: 'Format respons kategori tidak dikenali.',
      );
    }
    return [
      for (final entry in decoded)
        (id: entry['id'] as int, name: entry['name'] as String),
    ];
  }

  Future<void> saveItem({
    required Map<String, Object> fields,
    required String token,
    String? id,
    String? photoPath,
  }) async {
    const collection = '/api/v1/items/';
    final path = id == null ? collection : '$collection$id/';
    if (photoPath != null) {
      final multipart = fields.map((key, value) => MapEntry(key, '$value'));
      if (id == null) {
        await _apiClient.postMultipart(
          path,
          fields: multipart,
          token: token,
          filePath: photoPath,
        );
      } else {
        await _apiClient.patchMultipart(
          path,
          fields: multipart,
          token: token,
          filePath: photoPath,
        );
      }
    } else if (id == null) {
      await _apiClient.post(path, body: fields, token: token);
    } else {
      await _apiClient.patch(path, body: fields, token: token);
    }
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
