import 'package:isar_community/isar.dart';
import 'package:my_warung/features/product/data/models/product_local.dart';

class ProductLocalDatasource {
  ProductLocalDatasource(this._isar);
  final Isar _isar;

  Future<ProductLocal> add(ProductLocal product) async {
    await _ensureBarcodeAvailable(product.barcode);
    await _isar.writeTxn(() => _isar.productLocals.put(product));
    return product;
  }

  Future<ProductLocal> update(ProductLocal product) async {
    await _ensureBarcodeAvailable(product.barcode, exceptId: product.id);
    await _isar.writeTxn(() => _isar.productLocals.put(product));
    return product;
  }

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.productLocals.delete(id));

  Future<ProductLocal?> getById(int id) => _isar.productLocals.get(id);

  Future<ProductLocal?> getByBarcode(String barcode) {
    return _isar.productLocals
        .filter()
        .barcodeEqualTo(barcode, caseSensitive: false)
        .findFirst();
  }

  Future<List<ProductLocal>> getAll() => _isar.productLocals.where().findAll();

  Future<List<ProductLocal>> searchByName(String query) {
    return _isar.productLocals
        .filter()
        .nameContains(query, caseSensitive: false)
        .findAll();
  }

  Future<List<ProductLocal>> getByCategory(String category) {
    return _isar.productLocals
        .filter()
        .categoryEqualTo(category, caseSensitive: false)
        .findAll();
  }

  Future<void> _ensureBarcodeAvailable(String? barcode, {int? exceptId}) async {
    final normalized = barcode?.trim();
    if (normalized == null || normalized.isEmpty) return;
    final existing = await getByBarcode(normalized);
    if (existing != null && existing.id != exceptId) {
      throw StateError('Barcode sudah digunakan oleh produk lain.');
    }
  }
}
