import '../../core/models/rental_models.dart';
import 'item_model.dart';

extension ItemToRentalItem on Item {
  RentalItem toRentalItem() => RentalItem(
        id: id,
        name: name,
        category: category,
        pricePerDay: rentalPricePerDay,
        description: description,
        location: location,
        imageUrl: imageUrl.isEmpty ? null : imageUrl,
        isAvailable: canBeRented,
      );
}