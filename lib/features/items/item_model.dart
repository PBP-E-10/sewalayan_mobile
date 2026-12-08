class Item {
  const Item({
    required this.id,
    required this.name,
    required this.description,
    required this.rentalPricePerDay,
    this.category = '',
    this.location = '',
    this.imageUrl = '',
    this.ownerUsername = '',
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String description;
  final int rentalPricePerDay;
  final String category;
  final String location;
  final String imageUrl;
  final String ownerUsername;
  final bool isAvailable;

  factory Item.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['rental_price_per_day'] ??
        json['price_per_day'] ??
        json['price'] ??
        0;
    final parsedPrice = rawPrice is int
        ? rawPrice
        : rawPrice is num
            ? rawPrice.toInt()
            : int.tryParse(rawPrice.toString()) ?? 0;

    final rawOwner = json['owner_username'] ?? json['owner'];
    final ownerName = rawOwner is Map<String, dynamic>
        ? (rawOwner['username']?.toString() ?? '')
        : (rawOwner?.toString() ?? '');

    final rawAvailable = json['is_available'] ?? json['available'] ?? true;
    final available = rawAvailable is bool
        ? rawAvailable
        : rawAvailable.toString().toLowerCase() == 'true';

    return Item(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      rentalPricePerDay: parsedPrice,
      category: (json['category'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? json['image'] ?? '').toString(),
      ownerUsername: ownerName,
      isAvailable: available,
    );
  }
}