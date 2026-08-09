import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';

class SearchProductsByNameUsecase {
  SearchProductsByNameUsecase(this._repository);
  final ProductRepository _repository;

  Future<Either<Failure, List<Product>>> call(String query) {
    return _repository.searchProductsByName(query.trim());
  }
}
