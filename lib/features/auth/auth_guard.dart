import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/auth_provider.dart';
import '../widgets/routes.dart';

/// Memastikan pengguna sudah login. Kalau belum, buka layar login dan
/// kembalikan true hanya jika setelah kembali pengguna sudah login.
Future<bool> ensureLoggedIn(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  if (auth.isAuthenticated) return true;

  await Navigator.of(context).pushNamed(AppRoutes.login);
  return auth.isAuthenticated;
}