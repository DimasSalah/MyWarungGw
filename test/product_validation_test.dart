import 'package:flutter_test/flutter_test.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';
import 'package:my_warung/features/product/domain/usecases/product_validation.dart';

void main() {
  final now = DateTime.utc(2026);

  Product product({String name = 'Beras', double price = 15000}) => Product(
    name: name,
    category: 'Sembako',
    unitPrices: [ProductUnitPrice(label: '1 kg', price: price)],
    createdAt: now,
    updatedAt: now,
  );

  test('menolak produk tanpa nama', () {
    expect(validateProduct(product(name: '   ')).isLeft(), isTrue);
  });

  test('menolak harga nol atau negatif', () {
    expect(validateProduct(product(price: 0)).isLeft(), isTrue);
    expect(validateProduct(product(price: -1)).isLeft(), isTrue);
  });

  test('menerima produk dengan satu varian harga valid', () {
    expect(validateProduct(product()).isRight(), isTrue);
  });
}
