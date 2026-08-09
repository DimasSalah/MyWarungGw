import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class GetDebtorListUsecase {
  GetDebtorListUsecase(this._repository);
  final DebtRepository _repository;
  Future<Either<Failure, List<Debtor>>> call() => _repository.getDebtors();
}
