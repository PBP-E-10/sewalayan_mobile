import 'package:flutter_test/flutter_test.dart';
import 'package:sewalayan_mobile/core/api_exception.dart';

void main() {
  test('detail menjadi pesan umum', () {
    final e = ApiException.fromResponse(
      403,
      '{"detail":"Hanya pemilik yang boleh."}',
    );
    expect(e.message, 'Hanya pemilik yang boleh.');
    expect(e.isForbidden, isTrue);
  });

  test('error per field dipisahkan dari pesan umum', () {
    final e = ApiException.fromResponse(
      400,
      '{"price_per_day":["Harga sewa harus lebih dari 0."]}',
    );
    expect(e.fieldErrors['price_per_day'], 'Harga sewa harus lebih dari 0.');
    expect(e.message, 'Periksa kembali isian formulir.');
  });

  test('non_field_errors menjadi pesan umum', () {
    final e = ApiException.fromResponse(
      400,
      '{"non_field_errors":["Barang dengan kondisi ini tidak layak disewakan."]}',
    );
    expect(e.message, 'Barang dengan kondisi ini tidak layak disewakan.');
  });

  test('body bukan JSON memakai pesan umum berisi kode', () {
    final e = ApiException.fromResponse(502, '<html>Bad gateway</html>');
    expect(e.message, contains('502'));
  });

  test('409 terbaca sebagai konflik', () {
    final e = ApiException.fromResponse(
      409,
      '{"detail":"Masih ada penyewaan."}',
    );
    expect(e.isConflict, isTrue);
  });
}
