import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/features/debt/domain/usecases/add_debtor_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/get_debtor_list_usecase.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_list_state.dart';

class DebtorListCubit extends Cubit<DebtorListState> {
  DebtorListCubit({
    required this._getListUsecase,
    required this._addDebtorUsecase,
  }) : super(const DebtorListState());

  final GetDebtorListUsecase _getListUsecase;
  final AddDebtorUsecase _addDebtorUsecase;

  Future<void> load() async {
    emit(state.copyWith(status: DebtorListStatus.loading));
    final result = await _getListUsecase();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DebtorListStatus.failure,
          message: failure.message,
        ),
      ),
      (debtors) => emit(
        state.copyWith(
          status: debtors.isEmpty
              ? DebtorListStatus.empty
              : DebtorListStatus.loaded,
          debtors: debtors,
        ),
      ),
    );
  }

  void setQuery(String query) => emit(state.copyWith(query: query));
  void setSort(DebtorSort sort) => emit(state.copyWith(sort: sort));

  Future<String?> addDebtor(String name) async {
    final result = await _addDebtorUsecase(name);
    return result.fold((failure) => failure.message, (_) async {
      await load();
      return null;
    });
  }
}
