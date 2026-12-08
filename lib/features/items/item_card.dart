import 'package:flutter/material.dart';

import 'item_model.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.item,
    required this.onTap,
    super.key,
  });

  final Item item;
  final VoidCallback onTap;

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
    final colorScheme = Theme.of(context).colorScheme;
    final String statusText;
    final Color statusColor;
    if (item.isRented) {
      statusText = 'Disewa';
      statusColor = Colors.orange.shade800;
    } else if (!item.isAvailable) {
      statusText = 'Tidak tersedia';
      statusColor = Colors.grey.shade700;
    } else {
      statusText = 'Tersedia';
      statusColor = Colors.green.shade700;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ItemThumbnail(imageUrl: item.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name.isEmpty ? 'Barang Tanpa Nama' : item.name,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            statusText,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPrice(item.rentalPricePerDay),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (item.category.isNotEmpty || item.location.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (item.category.isNotEmpty) item.category,
                          if (item.location.isNotEmpty) item.location,
                        ].join(' • '),
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    final hasNetworkImage =
        trimmed.startsWith('http://') || trimmed.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 76,
        height: 76,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: hasNetworkImage
            ? Image.network(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.inventory_2_outlined,
                  size: 32,
                ),
              )
            : const Icon(
                Icons.inventory_2_outlined,
                size: 32,
              ),
      ),
    );
  }
}