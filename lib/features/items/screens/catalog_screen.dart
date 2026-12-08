import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/left_drawer.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_guard.dart';
import '../../auth/auth_provider.dart';
import '../../order/screens/item_rental_sheet.dart';
import '../item_form_data.dart';
import '../item_model.dart';
import '../item_provider.dart';
import '../item_service.dart';
import '../widgets/item_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Item>> _items;
  late Future<List<ItemCategory>> _categories;
  late final AppLifecycleListener _lifecycle;
  Timer? _debounce;
  String _query = '';
  int? _category;
  bool _mine = false;

  @override
  void initState() {
    super.initState();
    _items = _fetch();
    _categories = context.read<ItemService>().fetchCategories();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.isActive && ModalRoute.of(context)?.isCurrent == true) {
          _refresh();
        }
      },
    );
  }

  @override
  void didUpdateWidget(CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<List<Item>> _fetch() => context.read<ItemProvider>().fetchCatalog(
    query: _query,
    categoryId: _category,
    mine: _mine,
  );

  Future<void> _refresh() async {
    _debounce?.cancel();
    final request = _fetch();
    setState(() {
      _items = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder menampilkan pesan dari request ini.
    }
  }

  Future<void> _selectMine(bool mine) async {
    if (mine && !await ensureLoggedIn(context)) return;
    if (!mounted) return;
    _mine = mine;
    await _refresh();
  }

  Future<void> _addItem() async {
    if (await openItemForm(context) && mounted) await _refresh();
  }

  Future<void> _openDetail(Item item) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          itemId: item.id,
          onRequestRental: openItemRentalSheet,
        ),
      ),
    );
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final authenticated = context.watch<AuthProvider>().isAuthenticated;
    return Scaffold(
      drawer: const LeftDrawer(),
      appBar: AppBar(title: const Text('Katalog Barang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: (value) {
                _query = value;
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 350), _refresh);
              },
              decoration: const InputDecoration(
                hintText: 'Cari nama atau deskripsi barang',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Semua Barang'),
                selected: !_mine,
                onSelected: (_) => _selectMine(false),
              ),
              ChoiceChip(
                label: const Text('Barang Saya'),
                selected: _mine,
                onSelected: (_) => _selectMine(true),
              ),
            ],
          ),
          FutureBuilder<List<ItemCategory>>(
            future: _categories,
            builder: (context, state) {
              if (state.hasError) {
                return TextButton(
                  onPressed: () => setState(() {
                    _categories = context.read<ItemService>().fetchCategories();
                  }),
                  child: const Text('Muat ulang kategori'),
                );
              }
              final categories = state.data ?? const <ItemCategory>[];
              return SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _categoryChip(null, 'Semua Kategori'),
                    for (final category in categories)
                      _categoryChip(category.id, category.name),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _mine && !authenticated
                ? Center(
                    child: TextButton(
                      onPressed: () => _selectMine(true),
                      child: const Text('Masuk untuk melihat Barang Saya'),
                    ),
                  )
                : FutureBuilder<List<Item>>(
                    future: _items,
                    builder: (context, state) {
                      if (state.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state.hasError) {
                        final error = state.error;
                        return Center(
                          child: EmptyStateCard(
                            icon: Icons.cloud_off_outlined,
                            title: 'Katalog gagal dimuat',
                            subtitle: error is ApiException
                                ? error.message
                                : 'Data barang dari server tidak dapat dibaca.',
                            actionLabel: 'Coba lagi',
                            onAction: _refresh,
                          ),
                        );
                      }
                      final items = state.data ?? const <Item>[];
                      return RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: items.isEmpty ? 1 : items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (items.isEmpty) {
                              return const EmptyStateCard(
                                icon: Icons.storefront_outlined,
                                title: 'Barang tidak ditemukan',
                                subtitle: 'Coba ubah pencarian atau pilih kategori lain.',
                              );
                            }
                            final item = items[index];
                            return ItemCard(
                              item: item,
                              onTap: () => _openDetail(item),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(int? id, String name) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(name),
        selected: _category == id,
        onSelected: (_) {
          _category = id;
          _refresh();
        },
      ),
    );
  }
}
