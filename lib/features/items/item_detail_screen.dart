import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import '../feedback/widgets/item_review_section.dart';
import 'item_model.dart';
import 'item_provider.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    required this.item,
    super.key,
  });

  final Item item;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.item.id.isEmpty) return;
      final token = context.read<AuthProvider>().token;
      context.read<ItemProvider>().loadItemDetail(
            id: widget.item.id,
            token: token,
          );
    });
  }

  String _formatPrice(int price) {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp ${buffer.toString()}/hari';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ItemProvider>();
    final activeItem =
        (provider.selectedItem != null && provider.selectedItem!.id == widget.item.id)
            ? provider.selectedItem!
            : widget.item;

    final trimmedImage = activeItem.imageUrl.trim();
    final hasImage = trimmedImage.startsWith('http://') ||
        trimmedImage.startsWith('https://');
    final String statusText;
    final Color statusColor;
    if (activeItem.isRented) {
      statusText = 'Sedang Disewa';
      statusColor = Colors.orange.shade800;
    } else if (!activeItem.isAvailable) {
      statusText = 'Tidak Tersedia';
      statusColor = Colors.grey.shade700;
    } else {
      statusText = 'Tersedia';
      statusColor = Colors.green.shade700;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          activeItem.name.isEmpty ? 'Detail Barang' : activeItem.name,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                trimmedImage,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  activeItem.name.isEmpty
                      ? 'Barang Tanpa Nama'
                      : activeItem.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(statusText),
                backgroundColor: statusColor.withValues(alpha: 0.12),
                labelStyle: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatPrice(activeItem.rentalPricePerDay),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          const Divider(),
         _DetailRow(
            label: 'Kondisi',
            value: activeItem.conditionGrade.isEmpty
                ? '-'
                : activeItem.conditionGrade,
          ),
          _DetailRow(
            label: 'Lokasi',
            value: activeItem.location.isEmpty ? '-' : activeItem.location,
          ),
          _DetailRow(
            label: 'Pemilik',
            value: activeItem.ownerUsername.isEmpty
                ? '-'
                : activeItem.ownerUsername,
          ),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            'Deskripsi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            activeItem.description.isEmpty
                ? 'Tidak ada deskripsi tambahan.'
                : activeItem.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          ItemReviewSection(itemId: activeItem.id),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}