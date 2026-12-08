import 'package:material_ui/material_ui.dart';

import '../../../core/routes.dart';

const Color starColor = Color(0xFFF0B100);

const List<String> _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh hasil: "8 Des 2026". Ditulis manual supaya tidak perlu
/// initializeDateFormatting untuk locale id_ID.
String formatFeedbackDate(DateTime? date) {
  if (date == null) return '-';
  final local = date.toLocal();
  return '${local.day} ${_bulan[local.month - 1]} ${local.year}';
}

/// Bintang rating untuk ditampilkan (tidak bisa diklik).
class RatingStars extends StatelessWidget {
  const RatingStars({required this.rating, this.size = 18, super.key});

  final num rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final position = index + 1;
        final IconData icon;
        if (rating >= position) {
          icon = Icons.star_rounded;
        } else if (rating >= position - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: starColor);
      }),
    );
  }
}

/// Bintang rating yang bisa diketuk untuk memilih nilai 1-5.
class RatingInput extends StatelessWidget {
  const RatingInput({required this.value, required this.onChanged, super.key});

  final int value;
  final ValueChanged<int> onChanged;

  static const List<String> _labels = [
    'Pilih rating',
    'Sangat buruk',
    'Buruk',
    'Cukup',
    'Bagus',
    'Sangat bagus',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final star = index + 1;
            return IconButton(
              iconSize: 40,
              tooltip: '$star bintang',
              onPressed: () => onChanged(star),
              icon: Icon(
                value >= star ? Icons.star_rounded : Icons.star_outline_rounded,
                color: starColor,
              ),
            );
          }),
        ),
        Text(
          _labels[value.clamp(0, 5)],
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}

/// Kartu putih membulat, gaya daftar ala Grab.
class FeedbackCard extends StatelessWidget {
  const FeedbackCard({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

/// Tampilan kosong / error / perlu login dengan satu tombol aksi opsional.
class FeedbackMessage extends StatelessWidget {
  const FeedbackMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: scheme.primaryContainer,
              child: Icon(icon, size: 36, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ditampilkan kalau user belum login (mode tamu).
class LoginRequired extends StatelessWidget {
  const LoginRequired({required this.feature, super.key});

  final String feature;

  @override
  Widget build(BuildContext context) {
    return FeedbackMessage(
      icon: Icons.lock_outline,
      title: 'Masuk dulu, yuk',
      subtitle: 'Kamu perlu masuk akun untuk melihat $feature.',
      actionLabel: 'Masuk Akun',
      onAction: () => Navigator.of(context).pushNamed(AppRoutes.login),
    );
  }
}

/// Label status berwarna kecil (pill).
class StatusPill extends StatelessWidget {
  const StatusPill({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
