import 'package:flutter/foundation.dart';

import '../../core/api_exception.dart';
import 'item_model.dart';
import 'item_service.dart';

class ItemProvider extends ChangeNotifier {
  ItemProvider({required ItemService itemService}) : _itemService = itemService;

  final ItemService _itemService;

  List<Item> _items = [];
  Item? _selectedItem;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Item> get items {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_items);
    }
    return List.unmodifiable(
      _items.where((item) {
        final matchName = item.name.toLowerCase().contains(query);
        final matchCategory = item.category.toLowerCase().contains(query);
        final matchLocation = item.location.toLowerCase().contains(query);
        return matchName || matchCategory || matchLocation;
      }),
    );
  }

  Item? get selectedItem => _selectedItem;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadItems({String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _itemService.fetchItems(token: token);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat katalog barang: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadItemDetail({
    required String id,
    String? token,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedItem = await _itemService.fetchItemDetail(
        id: id,
        token: token,
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal memuat detail barang: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}