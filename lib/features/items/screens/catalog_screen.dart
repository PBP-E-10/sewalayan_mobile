import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_guard.dart';
import '../../auth/auth_provider.dart';
import '../../order/screens/item_rental_sheet.dart';
import '../item_form_data.dart';
import '../item_model.dart';
import '../item_provider.dart';
import '../item_service.dart';
import '../widgets/item_grid_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

enum _SortOption {
  relevant('Relevan'),
  cheapest('Harga terendah'),
  priciest('Harga tertinggi');

  const _SortOption(this.label);
  final String label;
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    this.isActive = true,
    this.initialCategoryId,
  });

  final bool isActive;
  final int? initialCategoryId;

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
  _SortOption _sort = _SortOption.relevant;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategoryId;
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
    } catch (_) {}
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

  List<Item> _sorted(List<Item> items) {
    final result = List<Item>.of(items);
    switch (_sort) {
      case _SortOption.relevant:
        break;
      case _SortOption.cheapest:
        result.sort(
          (a, b) => a.rentalPricePerDay.compareTo(b.rentalPricePerDay),
        );
      case _SortOption.priciest:
        result.sort(
          (a, b) => b.rentalPricePerDay.compareTo(a.rentalPricePerDay),
        );
    }
    return result;
  }

  Future<void> _pickCategory(List<ItemCategory> categories) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Pilih kategori',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _categoryOption(
              sheetContext,
              -1,
              'Semua kategori',
              Icons.apps_rounded,
            ),
            for (final category in categories)
              _categoryOption(
                sheetContext,
                category.id,
                category.name,
                categoryIcon(category.name),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _category = picked == -1 ? null : picked;
    await _refresh();
  }

  Widget _categoryOption(
    BuildContext sheetContext,
    int id,
    String name,
    IconData icon,
  ) {
    final selected = (_category ?? -1) == id;
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(name),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
      onTap: () => Navigator.pop(sheetContext, id),
    );
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<_SortOption>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Urutkan',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            for (final option in _SortOption.values)
              ListTile(
                title: Text(option.label),
                trailing: option == _sort
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(sheetContext, option),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final authenticated = context.watch<AuthProvider>().isAuthenticated;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  if (canPop) ...[
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 4),
                  ],
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cari barang',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Temukan barang sewaan di sekitarmu',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: TextField(
                onChanged: (value) {
                  _query = value;
                  _debounce?.cancel();
                  _debounce = Timer(
                    const Duration(milliseconds: 350),
                    _refresh,
                  );
                },
                decoration: const InputDecoration(
                  hintText: 'kamera, tenda, perkakas...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            FutureBuilder<List<ItemCategory>>(
              future: _categories,
              builder: (context, state) {
                final categories = state.data ?? const <ItemCategory>[];
                String categoryLabel = 'Kategori';
                for (final category in categories) {
                  if (category.id == _category) categoryLabel = category.name;
                }
                return SizedBox(
                  height: 40,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterPill(
                        label: categoryLabel,
                        selected: _category != null,
                        showArrow: true,
                        onTap: state.hasError
                            ? () => setState(() {
                                _categories = context
                                    .read<ItemService>()
                                    .fetchCategories();
                              })
                            : () => _pickCategory(categories),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Semua Barang',
                        selected: !_mine,
                        onTap: () => _selectMine(false),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Barang Saya',
                        selected: _mine,
                        onTap: () => _selectMine(true),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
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
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (state.hasError) {
                          final error = state.error;
                          return Padding(
                            padding: const EdgeInsets.all(20),
                            child: Center(
                              child: EmptyStateCard(
                                icon: Icons.cloud_off_outlined,
                                title: 'Katalog gagal dimuat',
                                subtitle: error is ApiException
                                    ? error.message
                                    : 'Data barang dari server tidak dapat dibaca.',
                                actionLabel: 'Coba lagi',
                                onAction: _refresh,
                              ),
                            ),
                          );
                        }
                        final items = _sorted(state.data ?? const <Item>[]);
                        return RefreshIndicator(
                          color: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          onRefresh: _refresh,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    12,
                                    8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${items.length} barang ditemukan',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _pickSort,
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppColors.textPrimary,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        child: Text(
                                          'Urutkan: ${_sort.label} ▾',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (items.isEmpty)
                                const SliverPadding(
                                  padding: EdgeInsets.symmetric(horizontal: 20),
                                  sliver: SliverToBoxAdapter(
                                    child: EmptyStateCard(
                                      icon: Icons.storefront_outlined,
                                      title: 'Barang tidak ditemukan',
                                      subtitle: 'Coba ubah pencarian atau pilih kategori lain.',
                                    ),
                                  ),
                                )
                              else
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    20,
                                    96,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 12,
                                          crossAxisSpacing: 12,
                                          mainAxisExtent: 250,
                                        ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) => ItemGridCard(
                                        item: items[index],
                                        onTap: () => _openDetail(items[index]),
                                      ),
                                      childCount: items.length,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showArrow = false,
  });

  final String label;
  final bool selected;
  final bool showArrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showArrow) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
