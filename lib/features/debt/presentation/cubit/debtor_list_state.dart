import 'package:equatable/equatable.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';

enum DebtorListStatus { loading, loaded, empty, failure }

enum DebtorSort { name, totalDebt }

class DebtorListState extends Equatable {
  const DebtorListState({
    this.status = DebtorListStatus.loading,
    this.debtors = const [],
    this.sort = DebtorSort.name,
    this.query = '',
    this.message,
  });
  final DebtorListStatus status;
  final List<Debtor> debtors;
  final DebtorSort sort;
  final String query;
  final String? message;

  List<Debtor> get visibleDebtors {
    final normalized = query.trim().toLowerCase();
    final results = debtors
        .where((item) => item.name.toLowerCase().contains(normalized))
        .toList();
    results.sort(
      sort == DebtorSort.name
          ? (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : (a, b) => b.cachedTotalDebt.compareTo(a.cachedTotalDebt),
    );
    return results;
  }

  DebtorListState copyWith({
    DebtorListStatus? status,
    List<Debtor>? debtors,
    DebtorSort? sort,
    String? query,
    String? message,
  }) {
    return DebtorListState(
      status: status ?? this.status,
      debtors: debtors ?? this.debtors,
      sort: sort ?? this.sort,
      query: query ?? this.query,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, debtors, sort, query, message];
}
