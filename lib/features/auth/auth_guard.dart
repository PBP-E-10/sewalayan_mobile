import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'auth_provider.dart';

/// Memastikan pengguna sudah login. Kalau belum, buka layar login dan
/// kembalikan true hanya jika setelah kembali pengguna sudah login.
Future<bool> ensureLoggedIn(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  if (auth.isAuthenticated) return true;

  await Navigator.of(context).pushNamed(AppRoutes.login);
  return auth.isAuthenticated;
}
