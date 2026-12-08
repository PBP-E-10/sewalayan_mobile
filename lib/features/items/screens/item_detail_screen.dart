import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/rental_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_guard.dart';
import '../../auth/auth_provider.dart';
import '../item_adapters.dart';
import '../item_form_data.dart';
import '../item_model.dart';
import '../item_provider.dart';
import '../widgets/item_badges.dart';
import '../widgets/item_location_map.dart';
import 'item_form_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.itemId,
    this.onRequestRental,
  });

  final String itemId;
  final Future<void> Function(BuildContext, Item)? onRequestRental;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ItemProvider>().loadItemDetail(widget.itemId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ItemProvider>();
    final auth = context.watch<AuthProvider>();
    final detail = provider.selectedItem;
    if (provider.isLoadingDetail ||
        detail?.id != widget.itemId ||
        provider.detailError != null) {
      final error = provider.detailError;
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Barang')),
        body: Center(
          child: error == null || provider.isLoadingDetail
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error),
                    TextButton(
                      onPressed: () => provider.loadItemDetail(widget.itemId),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
        ),
      );
    }
    final apiItem = detail!;
    final item = apiItem.toRentalItem();
    final isOwner =
        auth.isAuthenticated && auth.username == apiItem.ownerUsername;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          if (isOwner) ...[
            IconButton(
              tooltip: 'Edit Barang',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                if (await openItemForm(context, item: apiItem) &&
                    context.mounted) {
                  await provider.loadItemDetail(widget.itemId);
                }
              },
            ),
            IconButton(
              tooltip: 'Hapus Barang',
              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
              onPressed: provider.isSubmitting
                  ? null
                  : () => _confirmDelete(context, item),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: _buildHeroImage(item),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.category,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ItemStatusChip(item: apiItem),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${formatRupiah(item.pricePerDay)} / hari',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (item.location.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  item.location,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
          if (apiItem.hasCoordinates) ...[
            const SizedBox(height: 16),
            ItemLocationMap(
              location: LatLng(apiItem.latitude!, apiItem.longitude!),
            ),
          ],
          if (apiItem.conditionGrade.isNotEmpty ||
              apiItem.scores.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Kondisi barang',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ItemGradeChip(grade: apiItem.conditionGrade, compact: false),
            for (final entry in itemScoreLabels.entries)
              if (apiItem.scores[entry.key] case final score?
                  when score >= 1 && score <= 4)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${entry.value} ($score/4)'),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(value: score / 4),
                    ],
                  ),
                ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.description.isEmpty
                      ? 'Belum ada deskripsi untuk barang ini.'
                      : item.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  item.isAvailable && !isOwner && widget.onRequestRental != null
                  ? () async {
                      if (await ensureLoggedIn(context) && context.mounted) {
                        await widget.onRequestRental!(context, apiItem);
                      }
                    }
                  : null,
              child: Text(item.isAvailable ? 'Ajukan Sewa' : 'Tidak Tersedia'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage(RentalItem item) {
    if (item.imageUrl != null && item.imageUrl!.trim().isNotEmpty) {
      return Image.network(
        item.imageUrl!.trim(),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackImage(item),
      );
    }
    return _fallbackImage(item);
  }

  Widget _fallbackImage(RentalItem item) {
    return Container(
      color: AppColors.surfaceSoft,
      child: Icon(
        categoryIcon(item.category),
        size: 64,
        color: AppColors.primary,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, RentalItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus Barang?'),
        content: Text('Yakin ingin menghapus "${item.name}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final message = await context.read<ItemProvider>().deleteItem(item.id);
      if (!context.mounted) return;
      if (message == null) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }
}
