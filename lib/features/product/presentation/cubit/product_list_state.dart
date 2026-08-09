import 'package:equatable/equatable.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';

enum ProductListStatus { loading, loaded, empty, failure }

class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.loading,
    this.products = const [],
    this.message,
  });
  final ProductListStatus status;
  final List<Product> products;
  final String? message;

  @override
  List<Object?> get props => [status, products, message];
}
