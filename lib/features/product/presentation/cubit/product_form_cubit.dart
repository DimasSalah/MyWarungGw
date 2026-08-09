import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';
import 'package:my_warung/features/product/domain/usecases/add_product_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_product_by_barcode_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/update_product_usecase.dart';
import 'package:my_warung/features/product/presentation/cubit/product_form_state.dart';

class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit({
    required this._addUsecase,
    required this._updateUsecase,
    required this._getByBarcodeUsecase,
  }) : super(
         const ProductFormState(
           unitPrices: [ProductUnitPrice(label: '', price: 0)],
         ),
       );

  final AddProductUsecase _addUsecase;
  final UpdateProductUsecase _updateUsecase;
  final GetProductByBarcodeUsecase _getByBarcodeUsecase;

  void initialize(Product? product) {
    if (product == null) return;
    emit(
      ProductFormState(
        product: product,
        name: product.name,
        barcode: product.barcode ?? '',
        unitPrices: product.unitPrices,
      ),
    );
  }

  void setName(String value) =>
      emit(state.copyWith(name: value, clearMessage: true));
  void setBarcode(String value) =>
      emit(state.copyWith(barcode: value, clearMessage: true));

  Future<Product?> useScannedBarcode(String barcode) async {
    final result = await _getByBarcodeUsecase(barcode);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ProductFormStatus.failure,
            message: failure.message,
          ),
        );
        return null;
      },
      (existing) {
        if (existing != null && existing.id != state.product?.id) {
          return existing;
        }
        setBarcode(barcode);
        return null;
      },
    );
  }

  void updateUnit(int index, {String? label, String? price}) {
    final units = [...state.unitPrices];
    final current = units[index];
    units[index] = ProductUnitPrice(
      label: label ?? current.label,
      price: price == null
          ? current.price
          : CurrencyFormatter.parseInput(price),
      sortOrder: index,
    );
    emit(state.copyWith(unitPrices: units, clearMessage: true));
  }

  void addUnit() {
    emit(
      state.copyWith(
        unitPrices: [
          ...state.unitPrices,
          ProductUnitPrice(
            label: '',
            price: 0,
            sortOrder: state.unitPrices.length,
          ),
        ],
      ),
    );
  }

  void removeUnit(int index) {
    if (state.unitPrices.length == 1) return;
    final units = [...state.unitPrices]..removeAt(index);
    emit(
      state.copyWith(
        unitPrices: [
          for (var i = 0; i < units.length; i++)
            ProductUnitPrice(
              label: units[i].label,
              price: units[i].price,
              sortOrder: i,
            ),
        ],
      ),
    );
  }

  void setImageDraft(String path) {
    emit(
      state.copyWith(
        imageDraftPath: path,
        removeImage: false,
        clearMessage: true,
      ),
    );
  }

  void removeImage() {
    emit(
      state.copyWith(
        clearImageDraft: true,
        removeImage: true,
        clearMessage: true,
      ),
    );
  }

  Future<void> submit() async {
    final previous = state.product;
    final product = Product(
      id: previous?.id,
      barcode: state.barcode,
      imagePath: previous?.imagePath,
      name: state.name,
      category: previous?.category ?? 'Umum',
      unitPrices: state.unitPrices,
      createdAt: previous?.createdAt ?? DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    emit(state.copyWith(status: ProductFormStatus.saving, clearMessage: true));
    final result = previous == null
        ? await _addUsecase(product, imageDraftPath: state.imageDraftPath)
        : await _updateUsecase(
            product,
            imageDraftPath: state.imageDraftPath,
            removeImage: state.removeImage,
          );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProductFormStatus.failure,
          message: failure.message,
        ),
      ),
      (saved) => emit(
        state.copyWith(product: saved, status: ProductFormStatus.success),
      ),
    );
  }
}
