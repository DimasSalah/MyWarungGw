import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';
import 'package:my_warung/features/product/domain/services/product_image_storage.dart';
import 'package:my_warung/features/product/domain/usecases/product_validation.dart';

class AddProductUsecase {
  AddProductUsecase(this._repository, this._imageStorage);

  final ProductRepository _repository;
  final ProductImageStorage _imageStorage;

  Future<Either<Failure, Product>> call(
    Product product, {
    String? imageDraftPath,
  }) async {
    final validation = validateProduct(product);
    if (validation.isLeft()) return validation;

    String? savedImagePath;
    try {
      if (imageDraftPath != null) {
        savedImagePath = await _imageStorage.persistDraft(imageDraftPath);
      }
      final result = await _repository.addProduct(
        _withImage(product, savedImagePath),
      );
      if (result.isLeft() && savedImagePath != null) {
        await _imageStorage.delete(savedImagePath);
      }
      return result;
    } catch (error) {
      if (savedImagePath != null) await _imageStorage.delete(savedImagePath);
      return Left(CacheFailure(error.toString()));
    }
  }
}

Product _withImage(Product product, String? imagePath) => Product(
  id: product.id,
  barcode: product.barcode?.trim().isEmpty ?? true
      ? null
      : product.barcode?.trim(),
  imagePath: imagePath,
  name: product.name.trim(),
  category: product.category.trim(),
  unitPrices: product.unitPrices,
  createdAt: product.createdAt.toUtc(),
  updatedAt: product.updatedAt.toUtc(),
);
