import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sewalayan_mobile/core/api_client.dart';
import 'package:sewalayan_mobile/features/auth/auth_provider.dart';
import 'package:sewalayan_mobile/features/auth/auth_service.dart';
import 'package:sewalayan_mobile/features/items/item_service.dart';
import 'package:sewalayan_mobile/main.dart';

void main() {
  testWidgets('App menampilkan loading saat sesi dipulihkan', (tester) async {
    final apiClient = ApiClient();

    await tester.pumpWidget(
      SewalayanApp(
        apiClient: apiClient,
        authProvider: AuthProvider(AuthService(apiClient: apiClient)),
        itemService: ItemService(apiClient: apiClient),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}