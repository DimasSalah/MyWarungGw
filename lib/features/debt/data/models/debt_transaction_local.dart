import 'package:isar_community/isar.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';

part 'debt_transaction_local.g.dart';

@collection
class DebtTransactionLocal {
  Id id = Isar.autoIncrement;

  @Index()
  late int debtorId;

  @enumerated
  late DebtTransactionType type;

  late double amount;
  String? note;
  late DateTime date;
}
