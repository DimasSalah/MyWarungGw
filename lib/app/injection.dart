import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';
import 'package:my_warung/core/local/isar_service.dart';
import 'package:my_warung/core/services/backup_service.dart';
import 'package:my_warung/core/services/cubit_factory.dart';
import 'package:my_warung/core/services/product_image_service.dart';
import 'package:my_warung/features/backup/domain/usecases/export_data_usecase.dart';
import 'package:my_warung/features/backup/domain/usecases/get_last_backup_usecase.dart';
import 'package:my_warung/features/backup/domain/usecases/import_data_usecase.dart';
import 'package:my_warung/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:my_warung/features/debt/data/datasources/debt_local_datasource.dart';
import 'package:my_warung/features/debt/data/models/debt_transaction_local.dart';
import 'package:my_warung/features/debt/data/models/debtor_local.dart';
import 'package:my_warung/features/debt/data/repositories/debt_repository_impl.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';
import 'package:my_warung/features/debt/domain/usecases/add_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/add_debtor_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/delete_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/get_debtor_detail_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/get_debtor_list_usecase.dart';
import 'package:my_warung/features/debt/domain/usecases/update_debt_transaction_usecase.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_detail_cubit.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_list_cubit.dart';
import 'package:my_warung/features/product/data/datasources/product_local_datasource.dart';
import 'package:my_warung/features/product/data/models/product_local.dart';
import 'package:my_warung/features/product/data/repositories/product_repository_impl.dart';
import 'package:my_warung/features/product/domain/repositories/product_repository.dart';
import 'package:my_warung/features/product/domain/services/product_image_storage.dart';
import 'package:my_warung/features/product/domain/usecases/add_product_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_all_categories_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_product_by_barcode_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_product_catalog_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/get_products_by_category_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/search_products_by_name_usecase.dart';
import 'package:my_warung/features/product/domain/usecases/update_product_usecase.dart';
import 'package:my_warung/features/product/presentation/cubit/product_form_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_list_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_search_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (!getIt.isRegistered<IsarService>()) {
    getIt.registerLazySingleton<IsarService>(IsarService.new);
  }
  if (getIt.isRegistered<Isar>()) return;

  final isar = await getIt<IsarService>().open([
    ProductLocalSchema,
    DebtorLocalSchema,
    DebtTransactionLocalSchema,
  ]);
  getIt.registerLazySingleton<Isar>(() => isar);

  getIt.registerLazySingleton<ProductImageService>(ProductImageService.new);
  getIt.registerLazySingleton<ProductImageStorage>(
    () => getIt<ProductImageService>(),
  );
  getIt.registerLazySingleton<BackupService>(
    () => BackupService(getIt(), getIt()),
  );

  getIt.registerLazySingleton<ProductLocalDatasource>(
    () => ProductLocalDatasource(getIt()),
  );
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => AddProductUsecase(getIt(), getIt()));
  getIt.registerLazySingleton(() => UpdateProductUsecase(getIt(), getIt()));
  getIt.registerLazySingleton(() => DeleteProductUsecase(getIt(), getIt()));
  getIt.registerLazySingleton(() => GetProductByBarcodeUsecase(getIt()));
  getIt.registerLazySingleton(() => SearchProductsByNameUsecase(getIt()));
  getIt.registerLazySingleton(() => GetProductsByCategoryUsecase(getIt()));
  getIt.registerLazySingleton(() => GetAllCategoriesUsecase(getIt()));
  getIt.registerLazySingleton(() => GetProductCatalogUsecase(getIt()));
  getIt.registerFactory(() => ProductSearchCubit(getIt(), getIt()));
  getIt.registerFactory(
    () => ProductFormCubit(
      addUsecase: getIt(),
      updateUsecase: getIt(),
      getByBarcodeUsecase: getIt(),
    ),
  );
  getIt.registerFactory(
    () => ProductListCubit(getCatalogUsecase: getIt(), deleteUsecase: getIt()),
  );

  getIt.registerLazySingleton<DebtLocalDatasource>(
    () => DebtLocalDatasource(getIt()),
  );
  getIt.registerLazySingleton<DebtRepository>(
    () => DebtRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => AddDebtorUsecase(getIt()));
  getIt.registerLazySingleton(() => AddDebtTransactionUsecase(getIt()));
  getIt.registerLazySingleton(() => UpdateDebtTransactionUsecase(getIt()));
  getIt.registerLazySingleton(() => DeleteDebtTransactionUsecase(getIt()));
  getIt.registerLazySingleton(() => GetDebtorListUsecase(getIt()));
  getIt.registerLazySingleton(() => GetDebtorDetailUsecase(getIt()));
  getIt.registerFactory(
    () => DebtorListCubit(getListUsecase: getIt(), addDebtorUsecase: getIt()),
  );
  getIt.registerFactory(
    () => DebtorDetailCubit(
      getDetailUsecase: getIt(),
      addTransactionUsecase: getIt(),
      updateTransactionUsecase: getIt(),
      deleteTransactionUsecase: getIt(),
    ),
  );

  getIt.registerLazySingleton(() => ExportDataUsecase(getIt()));
  getIt.registerLazySingleton(() => ImportDataUsecase(getIt()));
  getIt.registerLazySingleton(() => GetLastBackupUsecase(getIt()));
  getIt.registerFactory(
    () => BackupCubit(
      exportUsecase: getIt(),
      importUsecase: getIt(),
      getLastBackupUsecase: getIt(),
    ),
  );

  getIt.registerLazySingleton(
    () => CubitFactory({
      ProductSearchCubit: () => getIt<ProductSearchCubit>(),
      ProductFormCubit: () => getIt<ProductFormCubit>(),
      ProductListCubit: () => getIt<ProductListCubit>(),
      DebtorListCubit: () => getIt<DebtorListCubit>(),
      DebtorDetailCubit: () => getIt<DebtorDetailCubit>(),
      BackupCubit: () => getIt<BackupCubit>(),
    }),
  );
}
