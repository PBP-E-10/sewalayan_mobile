import 'package:flutter/foundation.dart';

import '../../core/api_exception.dart';
import 'item_model.dart';
import 'item_service.dart';

class ItemProvider extends ChangeNotifier {
  ItemProvider({
    required this._itemService,
    this._tokenReader,
    this._onUnauthorized,
  });

  final ItemService _itemService;
  final String? Function()? _tokenReader;
  final Future<void> Function()? _onUnauthorized;

  List<Item> _items = [];
  Item? _selectedItem;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _detailError;
  int _loadRequestId = 0;

  /// Daftar yang sudah disaring kata kunci pencarian.
  List<Item> get items {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_items);
    return List.unmodifiable(
      _items.where(
        (item) =>
            item.name.toLowerCase().contains(query) ||
            item.category.toLowerCase().contains(query) ||
            item.location.toLowerCase().contains(query),
      ),
    );
  }

  List<Item> get allItems => List.unmodifiable(_items);

  /// Nama kategori yang muncul pada data (untuk chip filter).
  List<String> get categoryNames {
    final names =
        _items
            .map((e) => e.category.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return names;
  }

  Item? get selectedItem => _selectedItem;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get detailError => _detailError;

  Item? itemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  String? get _token => _tokenReader?.call();

  /// Endpoint baca bersifat publik, tetapi token yang sudah dicabut tetap
  /// ditolak (401). Dalam kasus itu: logout, lalu coba sekali lagi tanpa token.
  Future<T> _withTokenRetry<T>(
    Future<T> Function(String? token) request,
  ) async {
    final token = _token;
    try {
      return await request(token);
    } on ApiException catch (e) {
      if (e.isUnauthorized && token != null) {
        if (_token == token) await _onUnauthorized?.call();
        return request(null);
      }
      rethrow;
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadItems() async {
    final requestId = ++_loadRequestId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _withTokenRetry(
        (token) => _itemService.fetchItems(token: token),
      );
      if (requestId == _loadRequestId) _items = result;
    } on ApiException catch (e) {
      if (requestId == _loadRequestId) _errorMessage = e.message;
    } catch (_) {
      if (requestId == _loadRequestId) {
        _errorMessage = 'Data barang dari server tidak dapat dibaca.';
      }
    }

    if (requestId == _loadRequestId) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadItemDetail(String id) async {
    _isLoadingDetail = true;
    _detailError = null;
    notifyListeners();

    try {
      final item = await _withTokenRetry(
        (token) => _itemService.fetchItemDetail(id: id, token: token),
      );
      _selectedItem = item;
      final index = _items.indexWhere((e) => e.id == id);
      if (index != -1) {
        _items = [..._items]..[index] = item;
      }
    } on ApiException catch (e) {
      _detailError = e.isNotFound
          ? 'Barang tidak ditemukan atau sudah dihapus.'
          : e.message;
    } catch (_) {
      _detailError = 'Detail barang tidak dapat dibaca.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  /// Mengembalikan null jika berhasil, atau pesan error untuk ditampilkan.
  Future<String?> deleteItem(String id) async {
    final token = _token;
    _isSubmitting = true;
    notifyListeners();

    try {
      await _itemService.deleteItem(id: id, token: token);
      _items = _items.where((e) => e.id != id).toList();
      if (_selectedItem?.id == id) _selectedItem = null;
      return null;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        if (token != null && _token == token) await _onUnauthorized?.call();
        return 'Sesi berakhir. Silakan masuk lagi.';
      }
      return e.message; // termasuk pesan 409 dari server
    } catch (_) {
      return 'Gagal menghapus barang.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
