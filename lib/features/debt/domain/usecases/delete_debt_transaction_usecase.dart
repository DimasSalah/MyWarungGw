import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class DeleteDebtTransactionUsecase {
  DeleteDebtTransactionUsecase(this._repository);
  final DebtRepository _repository;

  Future<Either<Failure, void>> call(int transactionId) async {
    final transaction = await _repository.getTransactionById(transactionId);
    return transaction.fold(Left.new, (value) async {
      if (value == null) {
        return const Left(NotFoundFailure('Transaksi tidak ditemukan.'));
      }
      final delete = await _repository.deleteTransaction(transactionId);
      return delete.fold(
        Left.new,
        (_) => _repository.recalculateTotal(value.debtorId),
      );
    });
  }
}
