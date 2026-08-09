import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';

abstract class DebtRepository {
  Future<Either<Failure, Debtor>> addDebtor(Debtor debtor);
  Future<Either<Failure, Debtor?>> getDebtorById(int id);
  Future<Either<Failure, List<Debtor>>> getDebtors();
  Future<Either<Failure, DebtTransaction>> addTransaction(
    DebtTransaction transaction,
  );
  Future<Either<Failure, DebtTransaction>> updateTransaction(
    DebtTransaction transaction,
  );
  Future<Either<Failure, DebtTransaction?>> getTransactionById(int id);
  Future<Either<Failure, void>> deleteTransaction(int id);
  Future<Either<Failure, List<DebtTransaction>>> getTransactions(int debtorId);
  Future<Either<Failure, void>> recalculateTotal(int debtorId);
}
