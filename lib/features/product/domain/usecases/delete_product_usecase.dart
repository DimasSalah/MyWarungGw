import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';
import 'package:my_warung/features/product/domain/services/product_image_storage.dart';

class DeleteProductUsecase {
  DeleteProductUsecase(this._repository, this._imageStorage);

  final ProductRepository _repository;
  final ProductImageStorage _imageStorage;

  Future<Either<Failure, void>> call(int id) async {
    final productResult = await _repository.getProductById(id);
    return productResult.fold(Left.new, (product) async {
      if (product == null) {
        return const Left(NotFoundFailure('Produk tidak ditemukan.'));
      }
      final deleteResult = await _repository.deleteProduct(id);
      if (deleteResult.isRight() && product.imagePath != null) {
        try {
          await _imageStorage.delete(product.imagePath!);
        } catch (_) {
          // A missing file must not undo a successful database deletion.
        }
      }
      return deleteResult;
    });
  }
}
