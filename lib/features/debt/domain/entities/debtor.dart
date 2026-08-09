import 'package:equatable/equatable.dart';

class Debtor extends Equatable {
  const Debtor({
    this.id,
    required this.name,
    required this.createdAt,
    this.cachedTotalDebt = 0,
  });

  final int? id;
  final String name;
  final DateTime createdAt;
  final double cachedTotalDebt;

  @override
  List<Object?> get props => [id, name, createdAt, cachedTotalDebt];
}
