import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/config.dart';
import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/feedback/screens/report.dart';
import 'features/feedback/screens/review.dart';
import 'features/order/screens/order.dart';

import 'package:sewalayan_mobile/features/items/screens/catalog_screen.dart';

import 'features/items/item_provider.dart';
import 'features/items/item_service.dart';
import 'features/profile/profile_provider.dart';
import 'features/profile/profile_service.dart';
import 'features/profile/screens/profile.dart';
import 'home.dart';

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
        Provider<ItemService>.value(value: itemService),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ItemProvider>(
          lazy: false,
          create: (_) => ItemProvider(
            itemService: itemService,
            tokenReader: () => authProvider.token,
            onUnauthorized: authProvider.logout,
          )..loadItems(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(
            profileService: ProfileService(apiClient: apiClient),
          ),
        ),
      ],
      child: MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (_) => const _SewalayanHome(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.items: (_) => const CatalogScreen(),
          AppRoutes.orders: (_) => const OrderScreen(),
          AppRoutes.reviews: (_) => const ReviewPage(),
          AppRoutes.reports: (_) => const ReportPage(),
          AppRoutes.profile: (_) => const ProfileScreen(),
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return const HomeScreen();
  }
}
