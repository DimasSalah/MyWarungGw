import 'package:equatable/equatable.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';

class Product extends Equatable {
  const Product({
    this.id,
    this.barcode,
    this.imagePath,
    required this.name,
    required this.category,
    required this.unitPrices,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? barcode;
  final String? imagePath;
  final String name;
  final String category;
  final List<ProductUnitPrice> unitPrices;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    id,
    barcode,
    imagePath,
    name,
    category,
    unitPrices,
    createdAt,
    updatedAt,
  ];
}
