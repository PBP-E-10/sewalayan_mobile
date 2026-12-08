/// Model ulasan, mengikuti ReviewSerializer di Django
/// (review/serializers.py, endpoint /review/api/reviews/).
class Review {
  const Review({
    required this.id,
    required this.reviewerUsername,
    required this.orderId,
    required this.itemId,
    required this.itemName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.isOwner,
  });

  final int id;
  final String reviewerUsername;
  final String? orderId;
  final int? itemId;
  final String itemName;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  /// true kalau ulasan ini ditulis oleh user yang sedang login.
  final bool isOwner;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: _toInt(json['id']) ?? 0,
      reviewerUsername: (json['reviewer_username'] ?? 'Anonim').toString(),
      orderId: json['order_id']?.toString(),
      itemId: _toInt(json['item_id']),
      itemName: (json['item_name'] ?? '-').toString(),
      rating: _toInt(json['rating']) ?? 0,
      comment: (json['comment'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()),
      isOwner: json['is_owner'] == true,
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
