import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';

Either<Failure, Product> validateProduct(Product product) {
  if (product.name.trim().isEmpty) {
    return const Left(ValidationFailure('Nama produk tidak boleh kosong.'));
  }
  if (product.unitPrices.isEmpty) {
    return const Left(
      ValidationFailure('Minimal satu varian harga diperlukan.'),
    );
  }
  for (final unit in product.unitPrices) {
    if (unit.label.trim().isEmpty) {
      return const Left(ValidationFailure('Label satuan tidak boleh kosong.'));
    }
    if (unit.price <= 0) {
      return const Left(ValidationFailure('Harga harus lebih dari nol.'));
    }
  }
  return Right(product);
}
