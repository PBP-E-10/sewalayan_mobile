import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/api_exception.dart';
import '../../../core/models/rental_models.dart';
import '../../../core/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_provider.dart';
import '../order_service.dart';
import '../order_ui_extensions.dart';
import '../../items/screens/item_detail_screen.dart';
import 'item_rental_sheet.dart';

/// Detail of one order, for both roles. What the user sees and can do depends
/// on `order.isBuyer` / `order.isOwner` and `order.status` (the same rules the
/// server enforces):
///
///   requested --owner accepts--> accepted --buyer pays--> paid
///   --buyer picks up--> picked-up --owner validates return--> finished
///   (owner can decline a request; declining deletes the order)
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final OrderService _service =
      OrderService(apiClient: context.read<ApiClient>());
  bool _busy = false;

  RentalOrder? _find() {
    for (final o in RentalStore.instance.orders) {
      if (o.id == widget.orderId) return o;
    }
    return null;
  }

  void _openItem(RentalOrder order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          itemId: order.itemId,
          onRequestRental: openItemRentalSheet,
        ),
      ),
    );
  }

  /// Other pending requests on the same item (only visible to the owner).
  int _competing(RentalOrder order) => RentalStore.instance.orders
      .where((o) =>
          o.id != order.id &&
          o.itemId == order.itemId &&
          o.status == OrderStatus.requested &&
          o.isOwner)
      .length;

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true && mounted;
  }

  Future<void> _perform(Future<void> Function(String token) action) async {
    final token = context.read<AuthProvider>().token;
    if (token == null || _busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action(token);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _accept(RentalOrder order) async {
    final others = _competing(order);
    final ok = await _confirm(
      title: 'Setujui pengajuan?',
      message: others > 0
          ? 'Menyetujui pengajuan ini akan otomatis menolak $others pengajuan '
              'lain untuk barang ini.'
          : 'Barang akan ditandai tidak tersedia selama penyewaan berlangsung.',
      confirmLabel: 'Setujui',
    );
    if (!ok) return;
    await _perform((token) async {
      final updated = await _service.accept(order.id, token: token);
      RentalStore.instance.replaceOrder(updated);
      // The server deleted the competing requests; resync the whole list.
      try {
        RentalStore.instance.setOrders(await _service.fetchMine(token: token));
      } on ApiException {
        // Keep the local update; the list refreshes next time it is opened.
      }
    });
  }

  Future<void> _decline(RentalOrder order) async {
    final ok = await _confirm(
      title: 'Tolak pengajuan?',
      message: 'Pengajuan ini akan dihapus dan tidak bisa dikembalikan.',
      confirmLabel: 'Tolak',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context);
    await _perform((token) async {
      await _service.decline(order.id, token: token);
      RentalStore.instance.removeOrder(order.id);
      navigator.pop();
    });
  }

  Future<void> _pay(RentalOrder order) async {
    final ok = await _confirm(
      title: 'Bayar sekarang?',
      message: 'Total pembayaran ${formatRupiah(order.totalPrice)}.',
      confirmLabel: 'Bayar',
    );
    if (!ok) return;
    await _perform((token) async {
      RentalStore.instance
          .replaceOrder(await _service.pay(order.id, token: token));
    });
  }

  Future<void> _pickUp(RentalOrder order) async {
    final ok = await _confirm(
      title: 'Barang sudah diambil?',
      message: 'Pastikan barang sudah ada di tanganmu sebelum melanjutkan.',
      confirmLabel: 'Ya, sudah',
    );
    if (!ok) return;
    await _perform((token) async {
      RentalStore.instance
          .replaceOrder(await _service.pickUp(order.id, token: token));
    });
  }

  Future<void> _finish(RentalOrder order) async {
    final ok = await _confirm(
      title: 'Validasi pengembalian?',
      message:
          'Pastikan barang sudah dikembalikan dan dalam kondisi baik. Barang '
          'akan tersedia kembali untuk disewa.',
      confirmLabel: 'Selesaikan',
    );
    if (!ok) return;
    await _perform((token) async {
      RentalStore.instance
          .replaceOrder(await _service.finish(order.id, token: token));
    });
  }

  /// Text for the user who has nothing to do right now.
  String? _waitingHint(RentalOrder o) {
    if (o.needsAction) return null;
    switch (o.status) {
      case OrderStatus.requested:
        return 'Menunggu pemilik menyetujui pengajuanmu.';
      case OrderStatus.accepted:
        return 'Menunggu penyewa melakukan pembayaran.';
      case OrderStatus.paid:
        return 'Pembayaran sudah diterima. Menunggu penyewa mengambil barang.';
      case OrderStatus.pickedUp:
        return 'Barang sedang dipakai. Penyewa harus mengembalikannya tepat '
            'waktu, lalu pemilik memvalidasi pengembalian.';
      case OrderStatus.finished:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: RentalStore.instance,
      builder: (context, _) {
        final order = _find();
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Pesanan')),
            body: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: EmptyStateCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'Pesanan tidak ditemukan',
                  subtitle:
                      'Pesanan ini mungkin sudah ditolak atau dihapus.',
                ),
              ),
            ),
          );
        }

        final hint = _waitingHint(order);
        final competing = order.canAccept ? _competing(order) : 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Detail Pesanan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              _HeaderCard(order: order),
              const SizedBox(height: 12),
              _InfoCard(order: order),
              const SizedBox(height: 12),
              _TimelineCard(status: order.status),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Status',
                child: Text(
                  order.statusDetails,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              if (competing > 0) ...[
                const SizedBox(height: 12),
                _NoticeCard(
                  text: 'Ada $competing pengajuan lain untuk barang ini. '
                      'Menyetujui pengajuan ini akan menolak semuanya.',
                ),
              ],
              if (hint != null) ...[
                const SizedBox(height: 12),
                _NoticeCard(text: hint),
              ],
              const SizedBox(height: 20),
              ..._buildActions(order),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openItem(order),
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: const Text('Lihat Barang'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildActions(RentalOrder order) {
    final disabled = _busy;
    final widgets = <Widget>[];

    Widget primary(String label, VoidCallback onPressed) => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: disabled ? null : onPressed,
            child: Text(disabled ? 'Memproses...' : label),
          ),
        );

    if (order.canAccept) {
      widgets.add(primary('Setujui Pengajuan', () => _accept(order)));
    }
    if (order.canDecline) {
      widgets.add(const SizedBox(height: 10));
      widgets.add(
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: disabled ? null : () => _decline(order),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text('Tolak'),
          ),
        ),
      );
    }
    if (order.canPay) {
      widgets.add(primary('Bayar Sekarang', () => _pay(order)));
    }
    if (order.canPickUp) {
      widgets.add(primary('Barang Sudah Diambil', () => _pickUp(order)));
    }
    if (order.canFinish) {
      widgets.add(primary('Validasi Pengembalian', () => _finish(order)));
    }
    if (order.status == OrderStatus.finished && order.isBuyer) {
      widgets.add(
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.reviews),
            child: const Text('Beri Ulasan'),
          ),
        ),
      );
    }
    return widgets;
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.order});

  final RentalOrder order;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '#${order.id.substring(0, 8)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: order.status.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: order.status.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.itemName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.isOwner ? 'Kamu sebagai pemilik' : 'Kamu sebagai penyewa',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.order});

  final RentalOrder order;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Informasi Sewa',
      child: Column(
        children: [
          _InfoRow('Pemilik', order.owner),
          _InfoRow('Penyewa', order.buyer),
          _InfoRow('Harga per hari', formatRupiah(order.purchasePrice)),
          _InfoRow('Ambil pada', formatDate(order.takenAt)),
          _InfoRow('Kembalikan pada', formatDate(order.returnedAt)),
          _InfoRow('Durasi', '${order.durationDays} hari'),
          const Divider(height: 20),
          _InfoRow(
            'Total',
            formatRupiah(order.totalPrice),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: emphasize ? AppColors.primary : AppColors.textPrimary,
              fontSize: emphasize ? 15 : 13,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.values;
    return _SectionCard(
      title: 'Alur Penyewaan',
      child: Column(
        children: [
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(
                    step.index <= status.index
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: step.index <= status.index
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    step.label,
                    style: TextStyle(
                      color: step.index <= status.index
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: step == status
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.info),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }
}
