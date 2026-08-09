import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';
import 'package:my_warung/features/product/domain/services/product_image_storage.dart';
import 'package:my_warung/features/product/domain/usecases/product_validation.dart';

class UpdateProductUsecase {
  UpdateProductUsecase(this._repository, this._imageStorage);

  final ProductRepository _repository;
  final ProductImageStorage _imageStorage;

  Future<Either<Failure, Product>> call(
    Product product, {
    String? imageDraftPath,
    bool removeImage = false,
  }) async {
    if (product.id == null) {
      return const Left(ValidationFailure('Produk belum tersimpan.'));
    }
    final validation = validateProduct(product);
    if (validation.isLeft()) return validation;

    String? newImagePath;
    try {
      if (imageDraftPath != null) {
        newImagePath = await _imageStorage.persistDraft(imageDraftPath);
      }
      final targetImagePath = removeImage
          ? null
          : (newImagePath ?? product.imagePath);
      final result = await _repository.updateProduct(
        Product(
          id: product.id,
          barcode: product.barcode?.trim().isEmpty ?? true
              ? null
              : product.barcode?.trim(),
          imagePath: targetImagePath,
          name: product.name.trim(),
          category: product.category.trim(),
          unitPrices: product.unitPrices,
          createdAt: product.createdAt.toUtc(),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      if (result.isLeft() && newImagePath != null) {
        await _imageStorage.delete(newImagePath);
      }
      if (result.isRight() &&
          product.imagePath != null &&
          product.imagePath != targetImagePath) {
        await _imageStorage.delete(product.imagePath!);
      }
      return result;
    } catch (error) {
      if (newImagePath != null) await _imageStorage.delete(newImagePath);
      return Left(CacheFailure(error.toString()));
    }
  }
}
