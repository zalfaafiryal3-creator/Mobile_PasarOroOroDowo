import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_flutter/core/utils/rupiah_formatter.dart';

void main() {
  test('formats numeric and string prices with Indonesian thousands marks', () {
    expect(formatRupiah(3500), 'Rp 3.500');
    expect(formatRupiah('19000'), 'Rp 19.000');
    expect(formatRupiah('Rp 35.000'), 'Rp 35.000');
  });

  test('formats both endpoints of a price range', () {
    expect(formatRupiah('Rp 17500–Rp 20000'), 'Rp 17.500–Rp 20.000');
  });

  test('leaves non-price strings unchanged', () {
    expect(formatRupiah('Harga mengikuti stok'), 'Harga mengikuti stok');
  });
}
