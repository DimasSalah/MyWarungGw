import 'package:equatable/equatable.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';

enum ProductSearchStatus { initial, loading, loaded, empty, failure }

class ProductSearchState extends Equatable {
  const ProductSearchState({
    this.status = ProductSearchStatus.initial,
    this.results = const [],
    this.message,
  });

  final ProductSearchStatus status;
  final List<Product> results;
  final String? message;

  @override
  List<Object?> get props => [status, results, message];
}
