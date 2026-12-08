/// Ringkasan order yang dibutuhkan modul ulasan & laporan.
/// Diambil dari OrderSerializer (GET /order/api/new/order/).
/// Sengaja dibuat kecil supaya tidak bentrok dengan model order milik modul Rental.
class FeedbackOrder {
  const FeedbackOrder({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.owner,
    required this.buyer,
    required this.status,
    required this.isBuyer,
    required this.createdAt,
  });

  final String id;
  final int? itemId;
  final String itemName;
  final String owner;
  final String buyer;

  /// requested | accepted | paid | picked-up | finished
  final String status;
  final bool isBuyer;
  final DateTime? createdAt;

  bool get isFinished => status == 'finished';

  /// Lawan transaksi: kalau saya penyewa, yang dilaporkan pemilik; sebaliknya penyewa.
  String get counterpart => isBuyer ? owner : buyer;

  factory FeedbackOrder.fromJson(Map<String, dynamic> json) {
    return FeedbackOrder(
      id: (json['id'] ?? '').toString(),
      itemId: int.tryParse((json['item_id'] ?? '').toString()),
      itemName: (json['item_name'] ?? '-').toString(),
      owner: (json['owner'] ?? '').toString(),
      buyer: (json['buyer'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      isBuyer: json['is_buyer'] == true,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()),
    );
  }
}
