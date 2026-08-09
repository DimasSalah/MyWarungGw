import 'package:equatable/equatable.dart';

enum DebtTransactionType { debt, payment }

class DebtTransaction extends Equatable {
  const DebtTransaction({
    this.id,
    required this.debtorId,
    required this.type,
    required this.amount,
    this.note,
    required this.date,
  });

  final int? id;
  final int debtorId;
  final DebtTransactionType type;
  final double amount;
  final String? note;
  final DateTime date;

  @override
  List<Object?> get props => [id, debtorId, type, amount, note, date];
}
