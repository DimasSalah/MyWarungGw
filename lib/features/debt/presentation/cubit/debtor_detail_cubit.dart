import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/domain/usecases/add_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/delete_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/get_debtor_detail_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/update_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_detail_state.dart';

class DebtorDetailCubit extends Cubit<DebtorDetailState> {
  DebtorDetailCubit({
    required this._getDetailUsecase,
    required this._addTransactionUsecase,
    required this._updateTransactionUsecase,
    required this._deleteTransactionUsecase,
  }) : super(const DebtorDetailState());

  final GetDebtorDetailUsecase _getDetailUsecase;
  final AddDebtTransactionUsecase _addTransactionUsecase;
  final UpdateDebtTransactionUsecase _updateTransactionUsecase;
  final DeleteDebtTransactionUsecase _deleteTransactionUsecase;

  Future<void> load(int debtorId) async {
    emit(const DebtorDetailState());
    final result = await _getDetailUsecase(debtorId);
    result.fold(
      (failure) => emit(
        DebtorDetailState(
          status: DebtorDetailStatus.failure,
          message: failure.message,
        ),
      ),
      (detail) => emit(
        DebtorDetailState(
          status: detail == null
              ? DebtorDetailStatus.notFound
              : DebtorDetailStatus.loaded,
          detail: detail,
        ),
      ),
    );
  }

  Future<String?> saveTransaction(DebtTransaction transaction) async {
    final result = transaction.id == null
        ? await _addTransactionUsecase(transaction)
        : await _updateTransactionUsecase(transaction);
    return result.fold((failure) => failure.message, (_) async {
      await load(transaction.debtorId);
      return null;
    });
  }

  Future<String?> deleteTransaction(int id, int debtorId) async {
    final result = await _deleteTransactionUsecase(id);
    return result.fold((failure) => failure.message, (_) async {
      await load(debtorId);
      return null;
    });
  }
}
