import 'package:equatable/equatable.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';

enum ProductFormStatus { editing, saving, success, failure }

class ProductFormState extends Equatable {
  const ProductFormState({
    this.product,
    this.name = '',
    this.barcode = '',
    this.unitPrices = const [],
    this.imageDraftPath,
    this.removeImage = false,
    this.status = ProductFormStatus.editing,
    this.message,
  });

  final Product? product;
  final String name;
  final String barcode;
  final List<ProductUnitPrice> unitPrices;
  final String? imageDraftPath;
  final bool removeImage;
  final ProductFormStatus status;
  final String? message;

  bool get isEditingExisting => product?.id != null;

  ProductFormState copyWith({
    Product? product,
    String? name,
    String? barcode,
    List<ProductUnitPrice>? unitPrices,
    String? imageDraftPath,
    bool clearImageDraft = false,
    bool? removeImage,
    ProductFormStatus? status,
    String? message,
    bool clearMessage = false,
  }) {
    return ProductFormState(
      product: product ?? this.product,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      unitPrices: unitPrices ?? this.unitPrices,
      imageDraftPath: clearImageDraft
          ? null
          : imageDraftPath ?? this.imageDraftPath,
      removeImage: removeImage ?? this.removeImage,
      status: status ?? this.status,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    product,
    name,
    barcode,
    unitPrices,
    imageDraftPath,
    removeImage,
    status,
    message,
  ];
}
