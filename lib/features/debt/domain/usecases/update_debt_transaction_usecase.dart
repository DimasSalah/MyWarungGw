import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class UpdateDebtTransactionUsecase {
  UpdateDebtTransactionUsecase(this._repository);
  final DebtRepository _repository;

  Future<Either<Failure, void>> call(DebtTransaction transaction) async {
    if (transaction.id == null) {
      return const Left(ValidationFailure('Transaksi belum tersimpan.'));
    }
    if (transaction.amount <= 0) {
      return const Left(ValidationFailure('Nominal harus lebih dari nol.'));
    }
    final update = await _repository.updateTransaction(transaction);
    return update.fold(
      Left.new,
      (_) => _repository.recalculateTotal(transaction.debtorId),
    );
  }
}
