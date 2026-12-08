import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/feedback_order.dart';
import '../../../core/models/report.dart';
import '../../../core/widgets/left_drawer.dart';
import '../../auth/auth_provider.dart';
import '../feedback_service.dart';
import '../widgets/feedback_widgets.dart';
import 'report_form.dart';

/// Halaman "Laporan Saya" + tombol untuk membuat laporan baru dari sebuah order.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  Future<List<Report>>? _future;
  String? _loadedToken;

  /// Hanya dipakai di luar build (event handler), jadi aman memakai context.read.
  FeedbackService get _service =>
      FeedbackService(apiClient: context.read<ApiClient>());

  void _ensureLoaded(String? token, ApiClient apiClient) {
    if (token != null && token != _loadedToken) {
      _loadedToken = token;
      _future = FeedbackService(apiClient: apiClient)
          .fetchMyReports(token: token);
    }
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final future = _service.fetchMyReports(token: token);
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  /// Ambil semua order saya (sebagai penyewa dan sebagai pemilik barang).
  Future<List<FeedbackOrder>> _loadOrders(String token) async {
    final results = await Future.wait([
      _service.fetchOrders(token: token, asBuyer: true),
      _service.fetchOrders(token: token, asBuyer: false),
    ]);
    return [...results[0], ...results[1]];
  }

  Future<void> _pickOrderAndReport() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final order = await showModalBottomSheet<FeedbackOrder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _OrderPickerSheet(ordersFuture: _loadOrders(token)),
    );
    if (order == null || !mounted) return;

    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ReportFormPage(order: order)),
    );
    if (sent == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    _ensureLoaded(auth.token, context.watch<ApiClient>());

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Saya')),
      drawer: const LeftDrawer(),
      floatingActionButton: auth.isAuthenticated
          ? FloatingActionButton.extended(
              onPressed: _pickOrderAndReport,
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Buat Laporan'),
            )
          : null,
      body: !auth.isAuthenticated
          ? const LoginRequired(feature: 'laporanmu')
          : FutureBuilder<List<Report>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return FeedbackMessage(
                    icon: Icons.wifi_off_rounded,
                    title: 'Gagal memuat laporan',
                    subtitle: feedbackErrorMessage(snapshot.error!),
                    actionLabel: 'Coba Lagi',
                    onAction: _refresh,
                  );
                }
                final reports = snapshot.data ?? [];
                if (reports.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      children: const [
                        SizedBox(height: 80),
                        FeedbackMessage(
                          icon: Icons.verified_user_outlined,
                          title: 'Belum ada laporan',
                          subtitle:
                              'Ada masalah dengan barang atau pengguna? Ketuk '
                              '"Buat Laporan" di bawah.',
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: reports.length,
                    itemBuilder: (context, index) =>
                        _ReportCard(report: reports[index]),
                  ),
                );
              },
            ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final Report report;

  Color _statusColor(BuildContext context) {
    switch (report.status) {
      case 'in_review':
        return Colors.blue.shade700;
      case 'resolved':
        return Colors.green.shade700;
      case 'rejected':
        return Colors.grey.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FeedbackCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(report.itemName, style: textTheme.titleMedium),
              ),
              StatusPill(
                label: report.statusDisplay.isEmpty
                    ? report.status
                    : report.statusDisplay,
                color: _statusColor(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Melaporkan ${report.reportedUsername} • '
            '${formatFeedbackDate(report.createdAt)}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(report.reasonDisplay, style: textTheme.labelLarge),
          const SizedBox(height: 2),
          Text(report.description),
          if (report.adminNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Catatan admin: ${report.adminNote}'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet untuk memilih order yang mau dilaporkan.
class _OrderPickerSheet extends StatelessWidget {
  const _OrderPickerSheet({required this.ordersFuture});

  final Future<List<FeedbackOrder>> ordersFuture;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Pilih pesanan yang bermasalah',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<FeedbackOrder>>(
              future: ordersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return FeedbackMessage(
                    icon: Icons.wifi_off_rounded,
                    title: 'Gagal memuat pesanan',
                    subtitle: feedbackErrorMessage(snapshot.error!),
                  );
                }
                final orders = snapshot.data ?? [];
                if (orders.isEmpty) {
                  return const FeedbackMessage(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada pesanan',
                    subtitle: 'Laporan hanya bisa dibuat dari pesanan.',
                  );
                }
                return ListView.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return ListTile(
                      leading: Icon(
                        order.isBuyer
                            ? Icons.shopping_bag_outlined
                            : Icons.storefront_outlined,
                      ),
                      title: Text(order.itemName),
                      subtitle: Text(
                        '${order.isBuyer ? 'Kamu menyewa dari' : 'Disewa oleh'} '
                        '${order.counterpart} • ${order.status}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).pop(order),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
