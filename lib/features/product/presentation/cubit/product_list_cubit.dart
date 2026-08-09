import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_product_catalog_usecase.dart';
import 'package:my_warung/features/product/presentation/cubit/product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit({
    required this._getCatalogUsecase,
    required this._deleteUsecase,
  }) : super(const ProductListState());

  final GetProductCatalogUsecase _getCatalogUsecase;
  final DeleteProductUsecase _deleteUsecase;

  Future<void> load() async {
    emit(const ProductListState());
    final result = await _getCatalogUsecase();
    result.fold(
      (failure) => emit(
        ProductListState(
          status: ProductListStatus.failure,
          message: failure.message,
        ),
      ),
      (products) => emit(
        ProductListState(
          status: products.isEmpty
              ? ProductListStatus.empty
              : ProductListStatus.loaded,
          products: products,
        ),
      ),
    );
  }

  Future<String?> delete(int id) async {
    final result = await _deleteUsecase(id);
    return result.fold((failure) => failure.message, (_) async {
      await load();
      return null;
    });
  }
}
