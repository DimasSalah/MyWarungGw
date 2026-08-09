import 'package:isar_community/isar.dart';
import 'package:my_warung/features/debt/data/models/debt_transaction_local.dart';
import 'package:my_warung/features/debt/data/models/debtor_local.dart';

class DebtLocalDatasource {
  DebtLocalDatasource(this._isar);
  final Isar _isar;

  Future<DebtorLocal> addDebtor(DebtorLocal debtor) async {
    await _isar.writeTxn(() => _isar.debtorLocals.put(debtor));
    return debtor;
  }

  Future<DebtorLocal?> getDebtor(int id) => _isar.debtorLocals.get(id);
  Future<List<DebtorLocal>> getDebtors() =>
      _isar.debtorLocals.where().findAll();

  Future<DebtTransactionLocal> addTransaction(
    DebtTransactionLocal transaction,
  ) async {
    await _isar.writeTxn(() => _isar.debtTransactionLocals.put(transaction));
    return transaction;
  }

  Future<DebtTransactionLocal> updateTransaction(
    DebtTransactionLocal transaction,
  ) async {
    await _isar.writeTxn(() => _isar.debtTransactionLocals.put(transaction));
    return transaction;
  }

  Future<DebtTransactionLocal?> getTransaction(int id) =>
      _isar.debtTransactionLocals.get(id);
  Future<void> deleteTransaction(int id) =>
      _isar.writeTxn(() => _isar.debtTransactionLocals.delete(id));

  Future<List<DebtTransactionLocal>> getTransactions(int debtorId) {
    return _isar.debtTransactionLocals
        .filter()
        .debtorIdEqualTo(debtorId)
        .findAll();
  }

  Future<void> updateDebtor(DebtorLocal debtor) =>
      _isar.writeTxn(() => _isar.debtorLocals.put(debtor));
}
