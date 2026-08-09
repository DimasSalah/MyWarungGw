import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class AddDebtTransactionUsecase {
  AddDebtTransactionUsecase(this._repository);
  final DebtRepository _repository;

  Future<Either<Failure, void>> call(DebtTransaction transaction) async {
    if (transaction.amount <= 0) {
      return const Left(ValidationFailure('Nominal harus lebih dari nol.'));
    }
    final add = await _repository.addTransaction(transaction);
    return add.fold(
      Left.new,
      (_) => _repository.recalculateTotal(transaction.debtorId),
    );
  }
}
