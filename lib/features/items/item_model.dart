import '../../core/config.dart';
import 'item_form_data.dart';

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.description,
    required this.rentalPricePerDay,
    this.priceInput,
    this.categoryId,
    this.category = '',
    this.location = '',
    this.imageUrl = '',
    this.ownerUsername = '',
    this.isAvailable = true,
    this.isRented = false,
    this.conditionGrade = '',
    this.scores = const {},
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String description;
  final int rentalPricePerDay;
  final String? priceInput;
  final int? categoryId;
  final String category; // nama kategori (dari category_name)
  final String location;
  final String imageUrl;
  final String ownerUsername;
  final bool isAvailable;
  final bool isRented;
  final String conditionGrade;
  final Map<String, int> scores;
  final double? latitude;
  final double? longitude;

  bool get canBeRented => isAvailable && !isRented;
  bool get hasCoordinates =>
      (latitude?.abs() ?? 91) <= 90 && (longitude?.abs() ?? 181) <= 180;

  factory Item.fromJson(Map<String, dynamic> json) {
    final rawPrice =
        json['price_per_day'] ??
        json['rental_price_per_day'] ??
        json['price'] ??
        0;
    // DRF mengirim DecimalField sebagai string, mis. "75000.00".
    final parsedPrice = (_toDouble(rawPrice) ?? 0).round();

    final rawOwner = json['owner_username'] ?? json['owner'];
    final ownerName = rawOwner is Map<String, dynamic>
        ? (rawOwner['username']?.toString() ?? '')
        : (rawOwner?.toString() ?? '');

    final rawAvailable = json['is_available'] ?? json['available'] ?? true;
    final available = rawAvailable is bool
        ? rawAvailable
        : rawAvailable.toString().toLowerCase() == 'true';

    final rawCategory = json['category'];
    final categoryId = rawCategory is int
        ? rawCategory
        : int.tryParse('${rawCategory ?? ''}');

    return Item(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      rentalPricePerDay: parsedPrice,
      priceInput: rawPrice.toString(),
      categoryId: categoryId,
      category: (json['category_name'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      imageUrl: resolveMediaUrl(
        (json['image_url'] ?? json['image'] ?? '').toString(),
      ),
      ownerUsername: ownerName,
      isAvailable: available,
      isRented: json['is_rented'] == true,
      conditionGrade: (json['condition_grade'] ?? '').toString(),
      scores: Map.unmodifiable({
        for (final key in itemScoreLabels.keys)
          if (int.tryParse('${json[key]}') case final int score) key: score,
      }),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    final parsed = double.tryParse(value.toString());
    return parsed != null && parsed.isFinite ? parsed : null;
  }
}
