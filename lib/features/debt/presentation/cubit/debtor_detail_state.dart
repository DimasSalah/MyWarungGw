import 'package:equatable/equatable.dart';
import 'package:my_warung/features/debt/domain/entities/debtor_detail.dart';

enum DebtorDetailStatus { loading, loaded, notFound, failure }

class DebtorDetailState extends Equatable {
  const DebtorDetailState({
    this.status = DebtorDetailStatus.loading,
    this.detail,
    this.message,
  });
  final DebtorDetailStatus status;
  final DebtorDetail? detail;
  final String? message;

  @override
  List<Object?> get props => [status, detail, message];
}
