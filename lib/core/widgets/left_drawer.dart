import 'package:material_ui/material_ui.dart';
import 'package:sewalayan_mobile/core/theme/app_theme.dart';

import '../routes.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  void _open(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    final currentRoute = ModalRoute.of(context)?.settings.name;
    navigator.pop();
    if (currentRoute != route) navigator.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sewalayan',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () => _open(context, AppRoutes.home),
          ),
          ListTile(
            leading: const Icon(Icons.money_sharp),
            title: const Text('Order'),
            onTap: () => _open(context, AppRoutes.orders),
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('Item'),
            onTap: () => _open(context, AppRoutes.items),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () => _open(context, AppRoutes.profile),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Review'),
            onTap: () => _open(context, AppRoutes.reviews),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Report'),
            onTap: () => _open(context, AppRoutes.reports),
          ),
        ],
      ),
    );
  }
}
