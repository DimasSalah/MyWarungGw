import 'package:equatable/equatable.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';

class DebtorDetail extends Equatable {
  const DebtorDetail({required this.debtor, required this.transactions});
  final Debtor debtor;
  final List<DebtTransaction> transactions;

  @override
  List<Object> get props => [debtor, transactions];
}
