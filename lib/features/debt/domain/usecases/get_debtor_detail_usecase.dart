import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debtor_detail.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class GetDebtorDetailUsecase {
  GetDebtorDetailUsecase(this._repository);
  final DebtRepository _repository;

  Future<Either<Failure, DebtorDetail?>> call(int debtorId) async {
    final debtorResult = await _repository.getDebtorById(debtorId);
    return debtorResult.fold(Left.new, (debtor) async {
      if (debtor == null) return const Right(null);
      final transactions = await _repository.getTransactions(debtorId);
      return transactions.fold(
        Left.new,
        (items) => Right(DebtorDetail(debtor: debtor, transactions: items)),
      );
    });
  }
}
