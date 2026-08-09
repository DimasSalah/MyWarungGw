import 'package:dartz/dartz.dart';
import 'package:isar_community/isar.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/product/data/datasources/product_local_datasource.dart';
import 'package:my_warung/features/product/data/models/product_local.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._datasource);
  final ProductLocalDatasource _datasource;

  @override
  Future<Either<Failure, Product>> addProduct(Product product) async {
    try {
      return Right(_toEntity(await _datasource.add(_toLocal(product))));
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    try {
      return Right(_toEntity(await _datasource.update(_toLocal(product))));
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await _datasource.delete(id);
      return const Right(null);
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, Product?>> getProductById(int id) async {
    try {
      final local = await _datasource.getById(id);
      return Right(local == null ? null : _toEntity(local));
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, Product?>> getProductByBarcode(String barcode) async {
    try {
      final local = await _datasource.getByBarcode(barcode);
      return Right(local == null ? null : _toEntity(local));
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getAllProducts() =>
      _list(_datasource.getAll());

  @override
  Future<Either<Failure, List<Product>>> searchProductsByName(String query) =>
      _list(_datasource.searchByName(query));

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory(
    String category,
  ) => _list(_datasource.getByCategory(category));

  @override
  Future<Either<Failure, List<String>>> getAllCategories() async {
    try {
      final products = await _datasource.getAll();
      final categories =
          products.map((product) => product.category).toSet().toList()..sort();
      return Right(categories);
    } catch (error) {
      return Left(_failure(error));
    }
  }

  Future<Either<Failure, List<Product>>> _list(
    Future<List<ProductLocal>> source,
  ) async {
    try {
      final products = (await source).map(_toEntity).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return Right(products);
    } catch (error) {
      return Left(_failure(error));
    }
  }

  ProductLocal _toLocal(Product product) => ProductLocal()
    ..id = product.id ?? Isar.autoIncrement
    ..barcode = product.barcode
    ..imagePath = product.imagePath
    ..name = product.name
    ..category = product.category
    ..unitPrices = product.unitPrices
        .map(
          (unit) => ProductUnitPriceLocal()
            ..label = unit.label
            ..price = unit.price
            ..sortOrder = unit.sortOrder,
        )
        .toList()
    ..createdAt = product.createdAt
    ..updatedAt = product.updatedAt;

  Product _toEntity(ProductLocal local) => Product(
    id: local.id,
    barcode: local.barcode,
    imagePath: local.imagePath,
    name: local.name,
    category: local.category,
    unitPrices: local.unitPrices
        .map(
          (unit) => ProductUnitPrice(
            label: unit.label,
            price: unit.price,
            sortOrder: unit.sortOrder,
          ),
        )
        .toList(),
    createdAt: local.createdAt,
    updatedAt: local.updatedAt,
  );

  Failure _failure(Object error) {
    if (error is IsarUniqueViolationError || error is StateError) {
      return ValidationFailure(error.toString());
    }
    return CacheFailure(error.toString());
  }
}
