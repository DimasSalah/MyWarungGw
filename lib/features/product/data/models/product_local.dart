import 'package:isar_community/isar.dart';

part 'product_local.g.dart';

@collection
class ProductLocal {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true, caseSensitive: false)
  String? barcode;

  @Index(caseSensitive: false)
  late String name;

  @Index(caseSensitive: false)
  late String category;

  String? imagePath;
  List<ProductUnitPriceLocal> unitPrices = [];
  late DateTime createdAt;
  late DateTime updatedAt;
}

@embedded
class ProductUnitPriceLocal {
  late String label;
  late double price;
  int sortOrder = 0;
}
