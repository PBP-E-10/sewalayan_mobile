import 'package:flutter/foundation.dart';

enum OrderStatus {
  berlangsung,
  selesai,
  dibatalkan;

  String get label {
    switch (this) {
      case OrderStatus.berlangsung:
        return 'Berlangsung';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }

  static OrderStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'selesai':
      case 'completed':
        return OrderStatus.selesai;
      case 'dibatalkan':
      case 'cancelled':
        return OrderStatus.dibatalkan;
      default:
        return OrderStatus.berlangsung;
    }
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
  final String id;
  final RentalItem item;
  final DateTime startDate;
  final DateTime endDate;
  final int totalPrice;
  final OrderStatus status;

  const RentalOrder({
    required this.id,
    required this.item,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    this.status = OrderStatus.berlangsung,
  });

  RentalOrder copyWith({
    String? id,
    RentalItem? item,
    DateTime? startDate,
    DateTime? endDate,
    int? totalPrice,
    OrderStatus? status,
  }) {
    return RentalOrder(
      id: id ?? this.id,
      item: item ?? this.item,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
    );
  }

  factory RentalOrder.fromJson(Map<String, dynamic> json) {
    return RentalOrder(
      id: json['id']?.toString() ?? '',
      item: RentalItem.fromJson(json['item'] as Map<String, dynamic>),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      totalPrice: (json['total_price'] ?? 0) as int,
      status: OrderStatus.fromString(json['status']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item': item.toJson(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'total_price': totalPrice,
      'status': status.name,
    };
  }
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

/// Wadah data dinamis (mulai kosong, bisa diisi manual dari form maupun dari API Django).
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

  void updateOrderStatus(String orderId, OrderStatus status) {
    final index = _orders.indexWhere((e) => e.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: status);
      notifyListeners();
    }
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