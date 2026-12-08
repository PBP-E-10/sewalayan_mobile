import 'package:material_ui/material_ui.dart';

import '../../order/screens/item_rental_sheet.dart';

import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../../core/widgets/left_drawer.dart';
import '../item_provider.dart';
import '../widgets/item_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ItemProvider>();
    final categories = ['Semua', ...provider.categoryNames];

    return Scaffold(
      drawer: const LeftDrawer(),
      appBar: AppBar(
        title: const Text(
          'Katalog Barang',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openItemForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Builder(
        builder: (context) {
          final allItems = provider.allItems;
          if (provider.isLoading && allItems.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage case final message?) {
            return Center(
              child: EmptyStateCard(
                icon: Icons.cloud_off_outlined,
                title: message,
                subtitle: 'Tarik ulang data katalog dari server.',
                actionLabel: 'Coba lagi',
                onAction: provider.loadItems,
              ),
            );
          }
          final filtered = allItems.where((item) {
            final matchesCat =
                _selectedCategory == 'Semua' ||
                item.category == _selectedCategory;
            final q = _searchQuery.toLowerCase();
            final matchesSearch =
                q.isEmpty ||
                item.name.toLowerCase().contains(q) ||
                item.location.toLowerCase().contains(q) ||
                item.category.toLowerCase().contains(q);
            return matchesCat && matchesSearch;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama barang atau lokasi...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final selected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.onPrimary
                            : AppColors.textSecondary,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.loadItems,
                  child: filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Center(
                            child: EmptyStateCard(
                              icon: Icons.storefront_outlined,
                              title: allItems.isEmpty
                                  ? 'Katalog masih kosong'
                                  : 'Barang tidak ditemukan',
                              subtitle: allItems.isEmpty
                                  ? 'Tekan tombol Tambah di bawah untuk memasukkan barang pertama.'
                                  : 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                              actionLabel: allItems.isEmpty
                                  ? 'Tambah Barang'
                                  : null,
                              onAction: allItems.isEmpty
                                  ? () => openItemForm(context)
                                  : null,
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 88),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return ItemCard(
                              item: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailScreen(
                                      itemId: item.id,
                                      onRequestRental: openItemRentalSheet,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
