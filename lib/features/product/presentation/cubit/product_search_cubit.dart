import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/usecases/get_product_by_barcode_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/search_products_by_name_usecase.dart';
import 'package:my_warung/features/product/presentation/cubit/product_search_state.dart';

class ProductSearchCubit extends Cubit<ProductSearchState> {
  ProductSearchCubit(this._searchByNameUsecase, this._getByBarcodeUsecase)
    : super(const ProductSearchState());

  final SearchProductsByNameUsecase _searchByNameUsecase;
  final GetProductByBarcodeUsecase _getByBarcodeUsecase;

  Future<void> searchByName(String query) async {
    if (query.trim().isEmpty) {
      emit(const ProductSearchState());
      return;
    }
    emit(const ProductSearchState(status: ProductSearchStatus.loading));
    _emitList(await _searchByNameUsecase(query));
  }

  Future<Product?> searchByBarcode(String barcode) async {
    emit(const ProductSearchState(status: ProductSearchStatus.loading));
    final result = await _getByBarcodeUsecase(barcode);
    return result.fold(
      (failure) {
        emit(
          ProductSearchState(
            status: ProductSearchStatus.failure,
            message: failure.message,
          ),
        );
        return null;
      },
      (product) {
        emit(
          ProductSearchState(
            status: product == null
                ? ProductSearchStatus.empty
                : ProductSearchStatus.loaded,
            results: product == null ? const [] : [product],
          ),
        );
        return product;
      },
    );
  }

  void clear() => emit(const ProductSearchState());

  void _emitList(Either<Failure, List<Product>> result) {
    result.fold(
      (failure) => emit(
        ProductSearchState(
          status: ProductSearchStatus.failure,
          message: failure.message,
        ),
      ),
      (products) => emit(
        ProductSearchState(
          status: products.isEmpty
              ? ProductSearchStatus.empty
              : ProductSearchStatus.loaded,
          results: products,
        ),
      ),
    );
  }
}
