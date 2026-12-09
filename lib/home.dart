import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/shared_widgets.dart';
import 'features/auth/auth_provider.dart';
import 'features/items/item_form_data.dart';
import 'features/items/item_model.dart';
import 'features/items/item_provider.dart';
import 'features/items/item_service.dart';
import 'features/items/screens/catalog_screen.dart';
import 'features/items/screens/item_detail_screen.dart';
import 'features/items/widgets/item_grid_card.dart';
import 'features/items/widgets/item_image.dart';
import 'features/order/screens/item_rental_sheet.dart';
import 'features/order/screens/order.dart';
import 'features/profile/screens/profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_currentIndex == 0 && ModalRoute.of(context)?.isCurrent == true) {
          context.read<ItemProvider>().loadItems();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    if (index == 0) context.read<ItemProvider>().loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _BerandaTab(onSwitchTab: _switchTab),
      CatalogScreen(isActive: _currentIndex == 1),
      const OrderScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view_rounded),
              label: 'Katalog',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class _BerandaTab extends StatefulWidget {
  const _BerandaTab({required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  State<_BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<_BerandaTab> {
  late Future<List<ItemCategory>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = context.read<ItemService>().fetchCategories();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _openDetail(Item item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          itemId: item.id,
          onRequestRental: openItemRentalSheet,
        ),
      ),
    );
  }

  void _openCategory(ItemCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogScreen(initialCategoryId: category.id),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _categories = context.read<ItemService>().fetchCategories();
    });
    await context.read<ItemProvider>().loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final itemProvider = context.watch<ItemProvider>();
    final items = itemProvider.allItems;
    final username = auth.username;
    final displayName =
        auth.isAuthenticated && username != null && username.isNotEmpty
            ? username
            : 'Tamu';
    Item? bannerItem;
    for (final candidate in items) {
      if (candidate.imageUrl.isNotEmpty) {
        bannerItem = candidate;
        break;
      }
    }

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Text(
              '${_greeting()}, $displayName 👋',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mau sewa apa hari ini?',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            _SearchBarButton(onTap: () => widget.onSwitchTab(1)),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Kategori'),
            const SizedBox(height: 12),
            FutureBuilder<List<ItemCategory>>(
              future: _categories,
              builder: (context, state) {
                final categories = state.data ?? const <ItemCategory>[];
                if (state.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 84,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (categories.isEmpty) {
                  return const SizedBox.shrink();
                }
                final shown = categories.take(4).toList();
                return Row(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: i < shown.length
                            ? _CategoryTile(
                                category: shown[i],
                                onTap: () => _openCategory(shown[i]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            _PromoBanner(
              item: bannerItem,
              onTap: () => widget.onSwitchTab(1),
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'Pilihan untukmu',
              actionLabel: items.isEmpty ? null : 'Lihat semua',
              onAction: () => widget.onSwitchTab(1),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty && itemProvider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty && itemProvider.errorMessage != null)
              EmptyStateCard(
                icon: Icons.cloud_off_outlined,
                title: 'Barang gagal dimuat',
                subtitle: itemProvider.errorMessage!,
                actionLabel: 'Coba lagi',
                onAction: itemProvider.loadItems,
              )
            else if (items.isEmpty)
              const EmptyStateCard(
                icon: Icons.inventory_2_outlined,
                title: 'Belum ada barang tersedia',
                subtitle: 'Barang yang disewakan akan muncul di sini.',
              )
            else
              ItemGrid(
                items: items.take(4).toList(),
                onTapItem: _openDetail,
                shrinkWrap: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchBarButton extends StatelessWidget {
  const _SearchBarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.textSecondary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cari barang yang kamu butuhkan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              '$actionLabel ›',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final ItemCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Icon(
                categoryIcon(category.name),
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(height: 8),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.item, required this.onTap});

  final Item? item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bannerItem = item;
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SEWA LEBIH HEMAT',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Barang bagus,\nharga bersahabat.',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              if (bannerItem != null) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: ItemImage(item: bannerItem, iconSize: 32),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
