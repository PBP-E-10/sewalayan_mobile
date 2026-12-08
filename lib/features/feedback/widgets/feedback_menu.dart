import 'package:material_ui/material_ui.dart';

import '../screens/report.dart';
import '../screens/review.dart';

/// Kartu menu "Ulasan Saya" & "Laporan Saya", dipasang di tab Profil
/// (aplikasi memakai bottom navigation, bukan drawer).
class FeedbackMenuCard extends StatelessWidget {
  const FeedbackMenuCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.star_outline_rounded),
            title: const Text('Ulasan Saya'),
            subtitle: const Text('Beri rating untuk sewa yang sudah selesai'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReviewPage()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Laporan Saya'),
            subtitle: const Text('Laporkan masalah barang atau pengguna'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReportPage()),
            ),
          ),
        ],
      ),
    );
  }
}
