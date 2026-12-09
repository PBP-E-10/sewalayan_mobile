import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/feedback_order.dart';
import '../../../core/models/review.dart';
import '../../auth/auth_provider.dart';
import '../feedback_service.dart';
import '../widgets/feedback_widgets.dart';
import 'review_form.dart';

/// Data halaman ulasan: order selesai yang belum diulas + ulasan milik saya.
class _ReviewPageData {
  const _ReviewPageData({required this.pending, required this.myReviews});

  final List<FeedbackOrder> pending;
  final List<Review> myReviews;
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  Future<_ReviewPageData>? _future;
  String? _loadedToken;

  /// Dipanggil dari build: muat data kalau token baru (misal baru login).
  void _ensureLoaded(String? token, ApiClient apiClient) {
    if (token != null && token != _loadedToken) {
      _loadedToken = token;
      _future = _load(token, FeedbackService(apiClient: apiClient));
    }
  }

  /// Hanya dipakai di luar build (event handler), jadi aman memakai context.read.
  FeedbackService get _service =>
      FeedbackService(apiClient: context.read<ApiClient>());

  Future<_ReviewPageData> _load(String token, FeedbackService service) async {
    final results = await Future.wait([
      service.fetchOrders(token: token, asBuyer: true, status: 'finished'),
      service.fetchReviews(token: token, mine: true),
    ]);
    final finishedOrders = results[0] as List<FeedbackOrder>;
    final myReviews = results[1] as List<Review>;

    final reviewedOrderIds = myReviews.map((r) => r.orderId).toSet();
    final pending = finishedOrders
        .where((order) => !reviewedOrderIds.contains(order.id))
        .toList();
    return _ReviewPageData(pending: pending, myReviews: myReviews);
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final future = _load(token, _service);
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _openForm({
    required String orderId,
    required String itemName,
    Review? existing,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReviewFormPage(
          orderId: orderId,
          itemName: itemName,
          existing: existing,
        ),
      ),
    );
    if (saved == true) _refresh();
  }

  Future<void> _confirmDelete(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus ulasan?'),
        content: Text(
          'Ulasanmu untuk "${review.itemName}" akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _service.deleteReview(token: token, reviewId: review.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Ulasan berhasil dihapus.')),
      );
      _refresh();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(feedbackErrorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    _ensureLoaded(auth.token, context.watch<ApiClient>());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ulasan'),
          bottom: auth.isAuthenticated
              ? const TabBar(
                  tabs: [
                    Tab(text: 'Belum Diulas'),
                    Tab(text: 'Ulasan Saya'),
                  ],
                )
              : null,
        ),
        body: !auth.isAuthenticated
            ? const LoginRequired(feature: 'ulasanmu')
            : FutureBuilder<_ReviewPageData>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return FeedbackMessage(
                      icon: Icons.wifi_off_rounded,
                      title: 'Gagal memuat ulasan',
                      subtitle: feedbackErrorMessage(snapshot.error!),
                      actionLabel: 'Coba Lagi',
                      onAction: _refresh,
                    );
                  }
                  final data = snapshot.data!;
                  return TabBarView(
                    children: [
                      _buildPendingTab(data.pending),
                      _buildMyReviewsTab(data.myReviews),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildPendingTab(List<FeedbackOrder> orders) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            FeedbackMessage(
              icon: Icons.task_alt_rounded,
              title: 'Semua sewa sudah diulas',
              subtitle: 'Sewa yang sudah selesai akan muncul di sini.',
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          final scheme = Theme.of(context).colorScheme;
          return FeedbackCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.itemName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Pemilik: ${order.owner} • ${formatFeedbackDate(order.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: () =>
                      _openForm(orderId: order.id, itemName: order.itemName),
                  child: const Text('Ulas'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMyReviewsTab(List<Review> reviews) {
    if (reviews.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            FeedbackMessage(
              icon: Icons.rate_review_outlined,
              title: 'Belum ada ulasan',
              subtitle: 'Ulasan yang kamu tulis akan muncul di sini.',
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reviews.length,
        itemBuilder: (context, index) {
          final review = reviews[index];
          return FeedbackCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.itemName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit' && review.orderId != null) {
                          _openForm(
                            orderId: review.orderId!,
                            itemName: review.itemName,
                            existing: review,
                          );
                        } else if (value == 'delete') {
                          _confirmDelete(review);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Ubah')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    RatingStars(rating: review.rating),
                    const SizedBox(width: 8),
                    Text(
                      formatFeedbackDate(review.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                if (review.comment.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(review.comment),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
