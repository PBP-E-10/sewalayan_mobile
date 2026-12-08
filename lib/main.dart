import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/config.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/items/item_list_screen.dart';
import 'features/items/item_provider.dart';
import 'features/items/item_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final authService = AuthService(apiClient: apiClient);
  final authProvider = AuthProvider(authService)..restoreSession();
  final itemService = ItemService(apiClient: apiClient);

  runApp(
    SewalayanApp(
      apiClient: apiClient,
      authProvider: authProvider,
      itemService: itemService,
    ),
  );
}

class SewalayanApp extends StatelessWidget {
  const SewalayanApp({
    required this.apiClient,
    required this.authProvider,
    required this.itemService,
    super.key,
  });

  final ApiClient apiClient;
  final AuthProvider authProvider;
  final ItemService itemService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ItemProvider>(
          create: (_) => ItemProvider(itemService: itemService),
        ),
      ],
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: buildSewalayanTheme(),
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (_) => const _SewalayanHome(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.items: (_) => const ItemListScreen(),
        },
      ),
    );
  }
}

class _SewalayanHome extends StatelessWidget {
  const _SewalayanHome();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(appName),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                auth.isAuthenticated
                    ? 'Masuk sebagai ${auth.username ?? "Pengguna"}'
                    : 'Belum masuk (mode tamu)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.items);
                },
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Lihat Katalog Barang'),
              ),
              const SizedBox(height: 12),
              if (auth.isAuthenticated)
                OutlinedButton.icon(
                  onPressed: auth.logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                )
              else
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.login);
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Masuk Akun'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}