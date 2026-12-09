import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/review.dart';
import '../../auth/auth_provider.dart';
import '../feedback_service.dart';
import 'feedback_widgets.dart';

/// Rata-rata rating + daftar ulasan untuk satu barang.
/// Dipasang di halaman detail barang (modul Item): `ItemReviewSection(itemId: item.id)`.
class ItemReviewSection extends StatefulWidget {
  const ItemReviewSection({required this.itemId, super.key});

  final String itemId;

  @override
  State<ItemReviewSection> createState() => _ItemReviewSectionState();
}

class _ItemReviewSectionState extends State<ItemReviewSection> {
  late final FeedbackService _service;
  String? _token;
  late Future<List<Review>> _future;

  @override
  void initState() {
    super.initState();
    // context.read aman di initState; hasilnya disimpan untuk dipakai ulang.
    _service = FeedbackService(apiClient: context.read<ApiClient>());
    _token = context.read<AuthProvider>().token;
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant ItemReviewSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemId != widget.itemId) _future = _load();
  }

  Future<List<Review>> _load() async {
    // ID barang di Django berupa angka. Kalau bukan angka (data lokal),
    // jangan panggil API karena filter ?item= akan diabaikan server.
    if (int.tryParse(widget.itemId) == null) return const [];
    // Endpoint ini publik, token dikirim kalau ada supaya is_owner terisi.
    return _service.fetchReviews(itemId: widget.itemId, token: _token);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<Review>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.error_outline),
            title: const Text('Ulasan gagal dimuat'),
            trailing: TextButton(
              onPressed: () => setState(() => _future = _load()),
              child: const Text('Coba lagi'),
            ),
          );
        }

        final reviews = snapshot.data ?? [];
        final average = reviews.isEmpty
            ? 0.0
            : reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                  reviews.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ulasan Penyewa', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            FeedbackCard(
              child: Row(
                children: [
                  Text(
                    reviews.isEmpty ? '-' : average.toStringAsFixed(1),
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RatingStars(rating: average, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        reviews.isEmpty
                            ? 'Belum ada ulasan'
                            : '${reviews.length} ulasan',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (final review in reviews) _ReviewTile(review: review),
          ],
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final initial = review.reviewerUsername.isEmpty
        ? '?'
        : review.reviewerUsername[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 18, child: Text(initial)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.isOwner
                            ? '${review.reviewerUsername} (kamu)'
                            : review.reviewerUsername,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      formatFeedbackDate(review.createdAt),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                RatingStars(rating: review.rating, size: 16),
                if (review.comment.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(review.comment),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
