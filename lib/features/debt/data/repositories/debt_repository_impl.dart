import 'package:dartz/dartz.dart';
import 'package:isar_community/isar.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/data/datasources/debt_local_datasource.dart';
import 'package:my_warung/features/debt/data/models/debt_transaction_local.dart';
import 'package:my_warung/features/debt/data/models/debtor_local.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class DebtRepositoryImpl implements DebtRepository {
  DebtRepositoryImpl(this._datasource);
  final DebtLocalDatasource _datasource;

  @override
  Future<Either<Failure, Debtor>> addDebtor(Debtor debtor) async {
    try {
      return Right(
        _toDebtor(await _datasource.addDebtor(_toLocalDebtor(debtor))),
      );
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Debtor?>> getDebtorById(int id) async {
    try {
      final item = await _datasource.getDebtor(id);
      return Right(item == null ? null : _toDebtor(item));
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Debtor>>> getDebtors() async {
    try {
      final debtors = (await _datasource.getDebtors()).map(_toDebtor).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return Right(debtors);
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, DebtTransaction>> addTransaction(
    DebtTransaction transaction,
  ) async {
    try {
      return Right(
        _toTransaction(
          await _datasource.addTransaction(_toLocalTransaction(transaction)),
        ),
      );
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, DebtTransaction>> updateTransaction(
    DebtTransaction transaction,
  ) async {
    try {
      return Right(
        _toTransaction(
          await _datasource.updateTransaction(_toLocalTransaction(transaction)),
        ),
      );
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, DebtTransaction?>> getTransactionById(int id) async {
    try {
      final item = await _datasource.getTransaction(id);
      return Right(item == null ? null : _toTransaction(item));
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(int id) async {
    try {
      await _datasource.deleteTransaction(id);
      return const Right(null);
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DebtTransaction>>> getTransactions(
    int debtorId,
  ) async {
    try {
      final items = (await _datasource.getTransactions(
        debtorId,
      )).map(_toTransaction).toList()..sort((a, b) => b.date.compareTo(a.date));
      return Right(items);
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> recalculateTotal(int debtorId) async {
    try {
      final debtor = await _datasource.getDebtor(debtorId);
      if (debtor == null) {
        return const Left(NotFoundFailure('Pelanggan tidak ditemukan.'));
      }
      final transactions = await _datasource.getTransactions(debtorId);
      debtor.cachedTotalDebt = transactions.fold<double>(
        0,
        (total, item) => item.type == DebtTransactionType.debt
            ? total + item.amount
            : total - item.amount,
      );
      await _datasource.updateDebtor(debtor);
      return const Right(null);
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }

  DebtorLocal _toLocalDebtor(Debtor debtor) => DebtorLocal()
    ..id = debtor.id ?? Isar.autoIncrement
    ..name = debtor.name
    ..createdAt = debtor.createdAt
    ..cachedTotalDebt = debtor.cachedTotalDebt;

  DebtTransactionLocal _toLocalTransaction(DebtTransaction transaction) =>
      DebtTransactionLocal()
        ..id = transaction.id ?? Isar.autoIncrement
        ..debtorId = transaction.debtorId
        ..type = transaction.type
        ..amount = transaction.amount
        ..note = transaction.note
        ..date = transaction.date;

  Debtor _toDebtor(DebtorLocal local) => Debtor(
    id: local.id,
    name: local.name,
    createdAt: local.createdAt,
    cachedTotalDebt: local.cachedTotalDebt,
  );

  DebtTransaction _toTransaction(DebtTransactionLocal local) => DebtTransaction(
    id: local.id,
    debtorId: local.debtorId,
    type: local.type,
    amount: local.amount,
    note: local.note,
    date: local.date,
  );
}
