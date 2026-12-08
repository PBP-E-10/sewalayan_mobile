/// Model laporan, mengikuti ReportSerializer di Django
/// (review/serializers.py, endpoint /review/api/reports/).
class Report {
  const Report({
    required this.id,
    required this.reporterUsername,
    required this.reportedUsername,
    required this.orderId,
    required this.itemName,
    required this.reason,
    required this.reasonDisplay,
    required this.description,
    required this.status,
    required this.statusDisplay,
    required this.adminNote,
    required this.createdAt,
  });

  final int id;
  final String reporterUsername;
  final String reportedUsername;
  final String orderId;
  final String itemName;
  final String reason;
  final String reasonDisplay;
  final String description;

  /// open | in_review | resolved | rejected
  final String status;
  final String statusDisplay;
  final String adminNote;
  final DateTime? createdAt;

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: int.tryParse((json['id'] ?? '').toString()) ?? 0,
      reporterUsername: (json['reporter_username'] ?? '').toString(),
      reportedUsername: (json['reported_username'] ?? '').toString(),
      orderId: (json['order_id'] ?? '').toString(),
      itemName: (json['item_name'] ?? '-').toString(),
      reason: (json['reason'] ?? '').toString(),
      reasonDisplay: (json['reason_display'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      statusDisplay: (json['status_display'] ?? '').toString(),
      adminNote: (json['admin_note'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()),
    );
  }
}

/// Pilihan alasan laporan, sama dengan Report.REASON_CHOICES di Django.
const Map<String, String> reportReasons = {
  'damaged': 'Barang rusak / tidak sesuai deskripsi',
  'not_returned': 'Barang tidak dikembalikan',
  'late': 'Terlambat mengembalikan',
  'fraud': 'Penipuan',
  'other': 'Lainnya',
};
