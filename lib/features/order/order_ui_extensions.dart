import 'package:material_ui/material_ui.dart';

import '../../core/models/rental_models.dart';
import '../../core/theme/app_theme.dart';

/// Shared status styling for the order list and detail screens.
extension OrderStatusStyle on OrderStatus {
  Color get color {
    switch (this) {
      case OrderStatus.requested:
      case OrderStatus.accepted:
        return AppColors.info;
      case OrderStatus.paid:
      case OrderStatus.pickedUp:
        return AppColors.success;
      case OrderStatus.finished:
        return AppColors.textSecondary;
    }
  }

  Color get background {
    switch (this) {
      case OrderStatus.requested:
      case OrderStatus.accepted:
        return AppColors.infoSoft;
      case OrderStatus.paid:
      case OrderStatus.pickedUp:
        return AppColors.successSoft;
      case OrderStatus.finished:
        return AppColors.surfaceSoft;
    }
  }
}

extension RentalOrderUi on RentalOrder {
  /// True when the current user is the one who has to act next.
  bool get needsAction => canAccept || canPay || canPickUp || canFinish;
}
