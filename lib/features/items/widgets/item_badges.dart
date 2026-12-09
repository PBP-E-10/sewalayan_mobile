import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../item_model.dart';

class ItemStatusChip extends StatelessWidget {
  const ItemStatusChip({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color foreground;
    final Color background;
    if (item.isRented) {
      label = 'Disewa';
      foreground = AppColors.danger;
      background = AppColors.dangerSoft;
    } else if (!item.isAvailable) {
      label = 'Tidak Tersedia';
      foreground = AppColors.textSecondary;
      background = AppColors.surfaceSoft;
    } else {
      label = 'Tersedia';
      foreground = AppColors.success;
      background = AppColors.successSoft;
    }
    return _Pill(label: label, foreground: foreground, background: background);
  }
}

class ItemGradeChip extends StatelessWidget {
  const ItemGradeChip({super.key, required this.grade, this.compact = true});

  final String grade;

  /// compact: "Grade A". Tidak compact: "Grade A — Seperti Baru".
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (grade.trim().isEmpty) return const SizedBox.shrink();

    final Color foreground;
    final Color background;
    if (grade.startsWith('Grade A')) {
      foreground = AppColors.success;
      background = AppColors.successSoft;
    } else if (grade.startsWith('Grade B')) {
      foreground = AppColors.info;
      background = AppColors.infoSoft;
    } else if (grade.startsWith('Grade C')) {
      foreground = AppColors.primaryDark;
      background = AppColors.surfaceSoft;
    } else if (grade.startsWith('Grade D')) {
      foreground = AppColors.danger;
      background = AppColors.dangerSoft;
    } else {
      foreground = AppColors.textSecondary;
      background = AppColors.surfaceSoft;
    }
    return _Pill(
      label: compact ? grade.split(' — ').first : grade,
      foreground: foreground,
      background: background,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
