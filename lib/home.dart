import 'package:material_ui/material_ui.dart';

import 'features/order/screens/item_rental_sheet.dart';

import 'package:provider/provider.dart';

import 'core/models/rental_models.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/shared_widgets.dart';
import 'features/items/item_provider.dart';
import 'features/items/screens/catalog_screen.dart';
import 'features/items/screens/item_form_screen.dart';
import 'features/items/widgets/item_card.dart';
import 'features/items/screens/item_detail_screen.dart';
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 12,
          unselectedFontSize: 12,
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

class _BerandaTab extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const _BerandaTab({required this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: RentalStore.instance,
      builder: (context, _) {
        final store = RentalStore.instance;
        final user = store.currentUser;
        final itemProvider = context.watch<ItemProvider>();
        final items = itemProvider.allItems;
        final activeOrders = store.orders
            .where((o) => o.status == OrderStatus.berlangsung)
            .length;

        final displayName = (user != null && user.fullName.isNotEmpty)
            ? user.fullName
            : (user != null && user.username.isNotEmpty
                  ? user.username
                  : 'Pengguna');

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              // Header sambutan
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Halo,',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => openItemForm(context),
                    tooltip: 'Tambah Barang',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceSoft,
                      foregroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Banner utama
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sewalayan',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sewa kebutuhan harian lebih praktis & hemat',
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _MiniStatBadge(
                          label: 'Barang',
                          value: '${items.length}',
                        ),
                        const SizedBox(width: 10),
                        _MiniStatBadge(
                          label: 'Sewa Aktif',
                          value: '$activeOrders',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Aksi cepat
              Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.add_box_outlined,
                      label: 'Tambah Barang',
                      onTap: () => openItemForm(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.search_rounded,
                      label: 'Cari Katalog',
                      onTap: () => onSwitchTab(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'Pesanan',
                      onTap: () => onSwitchTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Daftar barang terbaru
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Barang Terbaru',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (items.isNotEmpty)
                    TextButton(
                      onPressed: () => onSwitchTab(1),
                      child: const Text('Lihat Semua'),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              if (items.isEmpty && itemProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (items.isEmpty && itemProvider.errorMessage != null)
                EmptyStateCard(
                  icon: Icons.cloud_off_outlined,
                  title: 'Barang gagal dimuat',
                  subtitle: itemProvider.errorMessage!,
                  actionLabel: 'Coba lagi',
                  onAction: itemProvider.loadItems,
                )
              else if (items.isEmpty)
                EmptyStateCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Belum ada barang tersedia',
                  subtitle: 'Tambahkan barang sewaan pertamamu langsung lewat form di aplikasi ini.',
                  actionLabel: 'Tambah Barang',
                  onAction: () => openItemForm(context),
                )
              else
                ...items
                    .take(4)
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ItemCard(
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
                        ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStatBadge extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStatBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.onPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onPrimaryMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
