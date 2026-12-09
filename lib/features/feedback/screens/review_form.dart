import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/review.dart';
import '../../auth/auth_provider.dart';
import '../feedback_service.dart';
import '../widgets/feedback_widgets.dart';

/// Form tulis ulasan baru (POST) atau ubah ulasan (PATCH) untuk satu order.
/// Mengembalikan `true` lewat Navigator.pop kalau berhasil disimpan.
class ReviewFormPage extends StatefulWidget {
  const ReviewFormPage({
    required this.orderId,
    required this.itemName,
    this.existing,
    super.key,
  });

  final String orderId;
  final String itemName;

  /// Diisi kalau sedang mengubah ulasan yang sudah ada.
  final Review? existing;

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _commentController;
  late int _rating;
  bool _isSubmitting = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _rating = widget.existing?.rating ?? 0;
    _commentController = TextEditingController(
      text: widget.existing?.comment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih rating 1 sampai 5 bintang dulu.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final service = FeedbackService(apiClient: context.read<ApiClient>());

    setState(() => _isSubmitting = true);
    try {
      await service.saveReview(
        token: token,
        orderId: widget.orderId,
        rating: _rating,
        comment: _commentController.text.trim(),
        isEdit: _isEdit,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Ulasan berhasil diperbarui.'
                : 'Terima kasih atas ulasanmu!',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(feedbackErrorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Ulasan' : 'Tulis Ulasan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FeedbackCard(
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
                          'Barang yang kamu sewa',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          widget.itemName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bagaimana pengalaman sewamu?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            RatingInput(
              value: _rating,
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _commentController,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: 'Ceritakan pengalamanmu (opsional)',
                hintText:
                    'Contoh: barang bersih, pemilik ramah dan tepat waktu.',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Kirim Ulasan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
