import 'package:flutter/foundation.dart';

enum OrderStatus {
  requested('requested', 'Diajukan'),
  accepted('accepted', 'Disetujui'),
  paid('paid', 'Terbayar'),
  pickedUp('picked-up', 'Dipakai'),
  finished('finished', 'Selesai');

  const OrderStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isRented =>
      this == accepted || this == paid || this == pickedUp;

  static OrderStatus fromApi(String value) {
    final v = value.trim().toLowerCase();
    return OrderStatus.values.firstWhere(
      (s) => s.apiValue == v,
      orElse: () => throw FormatException('Status order tidak dikenal: $value'),
    );
  }
}

class RentalItem {
  final String id;
  final String name;
  final String category;
  final int pricePerDay;
  final String description;
  final String location;
  final String? imageUrl;
  final bool isAvailable;
  final double rating;

  const RentalItem({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerDay,
    this.description = '',
    this.location = '',
    this.imageUrl,
    this.isAvailable = true,
    this.rating = 0.0,
  });

  RentalItem copyWith({
    String? id,
    String? name,
    String? category,
    int? pricePerDay,
    String? description,
    String? location,
    String? imageUrl,
    bool? isAvailable,
    double? rating,
  }) {
    return RentalItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      description: description ?? this.description,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
    );
  }

  factory RentalItem.fromJson(Map<String, dynamic> json) {
    return RentalItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      pricePerDay: (json['price_per_day'] ?? json['pricePerDay'] ?? 0) as int,
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      imageUrl: json['image_url'] ?? json['imageUrl'],
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price_per_day': pricePerDay,
      'description': description,
      'location': location,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'rating': rating,
    };
  }
}

class RentalOrder {
  final String id; // UUID
  final String itemId;
  final String itemName;
  final String owner; // username
  final String buyer; // username
  final OrderStatus status;
  final String statusDetails;
  final int purchasePrice;
  final DateTime createdAt;
  final DateTime takenAt;
  final DateTime returnedAt;
  final bool isBuyer;
  final bool isOwner;

  const RentalOrder({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.owner,
    required this.buyer,
    required this.status,
    required this.statusDetails,
    required this.purchasePrice,
    required this.createdAt,
    required this.takenAt,
    required this.returnedAt,
    required this.isBuyer,
    required this.isOwner,
  });

  int get durationDays {
    final diff = returnedAt.difference(takenAt).inDays;
    return diff < 1 ? 1 : diff;
  }

  int get totalPrice => purchasePrice * durationDays;

  // Which buttons to show; mirrors the permission checks in api_views.py
  bool get canAccept => isOwner && status == OrderStatus.requested;
  bool get canDecline => isOwner && status == OrderStatus.requested;
  bool get canPay => isBuyer && status == OrderStatus.accepted;
  bool get canPickUp => isBuyer && status == OrderStatus.paid;
  bool get canFinish => isOwner && status == OrderStatus.pickedUp;

  factory RentalOrder.fromJson(Map<String, dynamic> json) {
    return RentalOrder(
      id: json['id'].toString(),
      itemId: json['item_id'].toString(),
      itemName: json['item_name'] as String? ?? '',
      owner: json['owner'] as String? ?? '',
      buyer: json['buyer'] as String? ?? '',
      status: OrderStatus.fromApi(json['status'] as String),
      statusDetails: json['status_details'] as String? ?? '',
      purchasePrice: _parseMoney(json['purchase_price']),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      takenAt: DateTime.parse(json['taken_at'] as String).toLocal(),
      returnedAt: DateTime.parse(json['returned_at'] as String).toLocal(),
      isBuyer: json['is_buyer'] as bool? ?? false,
      isOwner: json['is_owner'] as bool? ?? false,
    );
  }

  static int _parseMoney(dynamic v) =>
      v is num ? v.round() : double.parse(v.toString()).round();
}

class UserProfile {
  final String username;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;

  const UserProfile({
    required this.username,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.avatarUrl,
  });

  UserProfile copyWith({
    String? username,
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
  }) {
    return UserProfile(
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      username: json['username'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
    };
  }
}

class RentalStore extends ChangeNotifier {
  RentalStore._();
  static final RentalStore instance = RentalStore._();

  final List<RentalItem> _items = [];
  final List<RentalOrder> _orders = [];
  UserProfile? _currentUser;

  List<RentalItem> get items => List.unmodifiable(_items);
  List<RentalOrder> get orders => List.unmodifiable(_orders);
  UserProfile? get currentUser => _currentUser;

  // --- Operasi Barang ---
  void setItems(List<RentalItem> newItems) {
    _items
      ..clear()
      ..addAll(newItems);
    notifyListeners();
  }

  void addItem(RentalItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void updateItem(RentalItem updatedItem) {
    final index = _items.indexWhere((e) => e.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // --- Operasi Pesanan ---
  void setOrders(List<RentalOrder> newOrders) {
    _orders
      ..clear()
      ..addAll(newOrders);
    notifyListeners();
  }

  void addOrder(RentalOrder order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  /// Swap in the server's version of an order (accept/pay/pick-up/finish all
  /// return the full updated order).
  void replaceOrder(RentalOrder updated) {
    final index = _orders.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      _orders[index] = updated;
      notifyListeners();
    }
  }

  /// Used after decline (the server deletes the order).
  void removeOrder(String orderId) {
    _orders.removeWhere((e) => e.id == orderId);
    notifyListeners();
  }

  // --- Operasi Profil ---
  void setUser(UserProfile? user) {
    _currentUser = user;
    notifyListeners();
  }

  void clearAll() {
    _items.clear();
    _orders.clear();
    _currentUser = null;
    notifyListeners();
  }
}
