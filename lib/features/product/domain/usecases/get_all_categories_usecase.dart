import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';

class GetAllCategoriesUsecase {
  GetAllCategoriesUsecase(this._repository);
  final ProductRepository _repository;

  Future<Either<Failure, List<String>>> call() =>
      _repository.getAllCategories();
}
