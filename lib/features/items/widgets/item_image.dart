import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../item_model.dart';

class ItemImage extends StatelessWidget {
  const ItemImage({super.key, required this.item, required this.iconSize});

  final Item item;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.surfaceSoft,
      child: Center(
        child: Icon(
          categoryIcon(item.category),
          color: AppColors.primary,
          size: iconSize,
        ),
      ),
    );
    if (item.imageUrl.isEmpty) return placeholder;
    return Image.network(
      item.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
