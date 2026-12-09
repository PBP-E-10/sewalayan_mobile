import 'package:flutter_test/flutter_test.dart';
import 'package:sewalayan_mobile/core/config.dart';

void main() {
  test('path relatif digabung dengan base URL', () {
    expect(resolveMediaUrl('/media/a.jpg'), '$apiBaseUrl/media/a.jpg');
  });

  test('http pada host yang sama dinaikkan ke skema base URL', () {
    final base = Uri.parse(apiBaseUrl);
    final insecure = 'http://${base.host}/media/a.jpg';
    expect(
      resolveMediaUrl(insecure),
      startsWith('${base.scheme}://${base.host}'),
    );
  });

  test('string kosong tetap kosong', () {
    expect(resolveMediaUrl('  '), '');
  });
}
