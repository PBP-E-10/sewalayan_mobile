import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sewalayan_mobile/core/api_client.dart';
import 'package:sewalayan_mobile/core/api_exception.dart';
import 'package:sewalayan_mobile/features/items/item_form_data.dart';
import 'package:sewalayan_mobile/features/items/item_model.dart';
import 'package:sewalayan_mobile/features/items/item_provider.dart';
import 'package:sewalayan_mobile/features/items/item_service.dart';

http.Response jsonResponse(Object data, int status) =>
    http.Response.bytes(utf8.encode(jsonEncode(data)), status);

void main() {
  final data = {
    'id': 35,
    'name': 'Karaoke Set',
    'category': 4,
    'category_name': 'Perlengkapan Pesta',
    'price_per_day': '100000.25',
    'is_available': true,
    'is_rented': true,
    'condition_grade': 'Grade A — Seperti Baru',
    'functional_score': 4,
  };

  test('membaca respons DRF dan mempertahankan desimal saat edit', () {
    final item = Item.fromJson(data);
    expect(item.id, '35');
    expect(item.rentalPricePerDay, 100000);
    expect(item.priceInput, '100000.25');
    expect(item.categoryId, 4);
    expect(item.category, 'Perlengkapan Pesta');
    expect(item.canBeRented, isFalse);
    expect(item.conditionGrade, 'Grade A — Seperti Baru');
    expect(item.scores, {'functional_score': 4});
  });

  test('pratinjau grade mengikuti penilaian Django', () {
    final scores = {for (final key in itemScoreLabels.keys) key: 4};
    expect(conditionGrade(scores), startsWith('Grade A'));
    scores['physical_score'] = 3;
    expect(conditionGrade(scores), startsWith('Grade B'));
    scores['functional_score'] = 3;
    expect(conditionGrade(scores), startsWith('Grade C'));
    scores['functional_score'] = 2;
    expect(conditionGrade(scores), startsWith('Grade D'));
    scores['safety_score'] = 2;
    expect(conditionGrade(scores), 'Tidak Layak Disewakan');
  });

  test('mengirim pencarian, kategori dan owner=me bersama token', () async {
    final service = ItemService(
      apiClient: ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/items/');
          expect(request.url.queryParameters, {
            'q': 'karaoke',
            'category': '4',
            'owner': 'me',
          });
          expect(request.headers['authorization'], 'Token session');
          return jsonResponse({
            'results': [data],
          }, 200);
        }),
      ),
    );
    final items = await service.fetchItems(
      query: 'karaoke',
      categoryId: 4,
      mine: true,
      token: 'session',
    );
    expect(items.single.name, 'Karaoke Set');
  });

  test('PATCH JSON mempertahankan harga dan boolean', () async {
    final service = ItemService(
      apiClient: ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'PATCH');
          expect(request.url.path, '/api/v1/items/35/');
          expect(jsonDecode(request.body), {
            'price_per_day': '100000.25',
            'is_available': false,
          });
          return jsonResponse(data, 200);
        }),
      ),
    );
    await service.saveItem(
      token: 'session',
      id: '35',
      fields: {'price_per_day': '100000.25', 'is_available': false},
    );
  });

  test('respons detail lama tidak menimpa detail terbaru', () async {
    final first = Completer<http.Response>();
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/35/')) return first.future;
        return jsonResponse({...data, 'id': 36}, 200);
      }),
    );
    final provider = ItemProvider(itemService: ItemService(apiClient: api));
    final old = provider.loadItemDetail('35');
    await provider.loadItemDetail('36');
    first.complete(jsonResponse(data, 200));
    await old;
    expect(provider.selectedItem?.id, '36');
    expect(provider.isLoadingDetail, isFalse);
    provider.dispose();
    api.dispose();
  });

  test(
    '401 logout, 403 dilaporkan, dan 409 mempertahankan pesan server',
    () async {
      var code = 401;
      String? token = 'session';
      final api = ApiClient(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({'detail': 'Pesan server $code'}),
            code,
          );
        }),
      );
      final provider = ItemProvider(
        itemService: ItemService(apiClient: api),
        tokenReader: () => token,
        onUnauthorized: () async => token = null,
      );
      await expectLater(
        provider.fetchCatalog(mine: true),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      expect(token, isNull);
      token = 'new-session';
      code = 403;
      expect(await provider.deleteItem('35'), 'Pesan server 403');
      expect(token, 'new-session');
      code = 409;
      expect(await provider.deleteItem('35'), 'Pesan server 409');
      provider.dispose();
      api.dispose();
    },
  );

  test('katalog membedakan koneksi putus dan waktu tunggu habis', () async {
    final offline = ApiClient(
      client: MockClient((_) async {
        throw http.ClientException('offline');
      }),
    );
    final slow = ApiClient(
      client: MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 5),
    );
    await expectLater(
      ItemService(apiClient: offline).fetchItems(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'pesan',
          contains('koneksi internet'),
        ),
      ),
    );
    await expectLater(
      ItemService(apiClient: slow).fetchItems(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'pesan',
          contains('tidak merespons'),
        ),
      ),
    );
    offline.dispose();
    slow.dispose();
  });
}
