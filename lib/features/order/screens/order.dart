import 'package:flutter/material.dart';
import '../../../core/models/rental_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  OrderStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: RentalStore.instance,
        builder: (context, _) {
          final allOrders = RentalStore.instance.orders;
          final filtered = _filterStatus == null
              ? allOrders
              : allOrders.where((o) => o.status == _filterStatus).toList();

          return Column(
            children: [
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _statusChip(label: 'Semua', status: null),
                    const SizedBox(width: 8),
                    _statusChip(
                      label: 'Berlangsung',
                      status: OrderStatus.berlangsung,
                    ),
                    const SizedBox(width: 8),
                    _statusChip(label: 'Selesai', status: OrderStatus.selesai),
                    const SizedBox(width: 8),
                    _statusChip(
                      label: 'Dibatalkan',
                      status: OrderStatus.dibatalkan,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Center(
                          child: EmptyStateCard(
                            icon: Icons.receipt_long_outlined,
                            title: 'Belum ada pesanan',
                            subtitle:
                                'Pilih barang di tab Katalog lalu tekan Sewa Sekarang untuk membuat pesanan.',
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _OrderCard(order: filtered[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statusChip({required String label, required OrderStatus? status}) {
    final selected = _filterStatus == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.onPrimary : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      onSelected: (_) => setState(() => _filterStatus = status),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final RentalOrder order;

  const _OrderCard({required this.order});

  Color get _statusColor {
    switch (order.status) {
      case OrderStatus.berlangsung:
        return AppColors.success;
      case OrderStatus.selesai:
        return AppColors.info;
      case OrderStatus.dibatalkan:
        return AppColors.danger;
    }
  }

  Color get _statusBackground {
    switch (order.status) {
      case OrderStatus.berlangsung:
        return AppColors.successSoft;
      case OrderStatus.selesai:
        return AppColors.infoSoft;
      case OrderStatus.dibatalkan:
        return AppColors.dangerSoft;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.id,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.item.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.date_range_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '${formatDate(order.startDate)} - ${formatDate(order.endDate)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              Text(
                formatRupiah(order.totalPrice),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (order.status == OrderStatus.berlangsung) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      RentalStore.instance.updateOrderStatus(
                        order.id,
                        OrderStatus.dibatalkan,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Batalkan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      RentalStore.instance.updateOrderStatus(
                        order.id,
                        OrderStatus.selesai,
                      );
                    },
                    child: const Text('Selesaikan'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}