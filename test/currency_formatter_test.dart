import 'package:flutter_test/flutter_test.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';

void main() {
  test('menampilkan nilai dalam format rupiah tanpa desimal', () {
    expect(CurrencyFormatter.format(15000), 'Rp 15.000');
    expect(CurrencyFormatter.formatInput(15000), '15.000');
  });

  test('mengubah input rupiah kembali menjadi angka', () {
    expect(CurrencyFormatter.parseInput('Rp 1.250.000'), 1250000);
  });

  test('formatter input menambahkan pemisah ribuan', () {
    final result = RupiahInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '1250000'),
    );

    expect(result.text, '1.250.000');
    expect(result.selection.baseOffset, result.text.length);
  });
}
