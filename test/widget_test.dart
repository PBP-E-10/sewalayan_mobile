import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sewalayan_mobile/core/api_client.dart';
import 'package:sewalayan_mobile/features/auth/auth_provider.dart';
import 'package:sewalayan_mobile/features/auth/auth_service.dart';
import 'package:sewalayan_mobile/features/items/item_service.dart';
import 'package:sewalayan_mobile/main.dart';

void main() {
  testWidgets('App menampilkan loading saat sesi dipulihkan', (tester) async {
    final apiClient = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
    );

    await tester.pumpWidget(
      SewalayanApp(
        apiClient: apiClient,
        authProvider: AuthProvider(AuthService(apiClient: apiClient)),
        itemService: ItemService(apiClient: apiClient),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('katalog menampilkan keadaan kosong dan mengirim pencarian', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final queries = <String>[];
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/v1/items/') {
          queries.add(request.url.queryParameters['q'] ?? '');
        }
        return http.Response('[]', 200);
      }),
    );
    final auth = AuthProvider(AuthService(apiClient: api));
    await auth.restoreSession();
    await tester.pumpWidget(
      SewalayanApp(
        apiClient: api,
        authProvider: auth,
        itemService: ItemService(apiClient: api),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();
    expect(find.text('Barang tidak ditemukan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kamera');
    await tester.pump(const Duration(milliseconds: 349));
    expect(queries, isNot(contains('kamera')));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(queries, contains('kamera'));
    expect(find.text('Barang tidak ditemukan'), findsOneWidget);
  });

  testWidgets(
    'katalog dan beranda membaca barang baru saat tab dibuka kembali',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      var items = '[]';
      final api = ApiClient(
        client: MockClient((request) async {
          return http.Response(
            request.url.path == '/api/v1/items/' ? items : '[]',
            200,
          );
        }),
      );
      final auth = AuthProvider(AuthService(apiClient: api));
      await auth.restoreSession();
      await tester.pumpWidget(
        SewalayanApp(
          apiClient: api,
          authProvider: auth,
          itemService: ItemService(apiClient: api),
        ),
      );
      await tester.pumpAndSettle();

      items = '[{"id":101,"name":"Barang baru dari web","price_per_day":"25000.00"}]';
      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Barang baru dari web'), findsOneWidget);

      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Barang baru dari web'), findsOneWidget);
    },
  );
}
