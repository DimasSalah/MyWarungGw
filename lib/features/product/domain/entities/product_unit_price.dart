import 'package:equatable/equatable.dart';

class ProductUnitPrice extends Equatable {
  const ProductUnitPrice({
    required this.label,
    required this.price,
    this.sortOrder = 0,
  });

  final String label;
  final double price;
  final int sortOrder;

  @override
  List<Object> get props => [label, price, sortOrder];
}
