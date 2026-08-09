import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_warung/app/injection.dart';
import 'package:my_warung/app/main_navigation.dart';
import 'package:my_warung/core/services/cubit_factory.dart';
import 'package:my_warung/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:my_warung/features/backup/presentation/screen/backup_screen.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_detail_cubit.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_list_cubit.dart';
import 'package:my_warung/features/debt/presentation/screen/debtor_detail_screen.dart';
import 'package:my_warung/features/debt/presentation/screen/debtor_list_screen.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/presentation/cubit/product_form_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_list_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_search_cubit.dart';
import 'package:my_warung/features/product/presentation/screen/product_form_screen.dart';
import 'package:my_warung/features/product/presentation/screen/product_list_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/products',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          MainNavigationShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/products',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) =>
                        getIt<CubitFactory>().create<ProductListCubit>(),
                  ),
                  BlocProvider(
                    create: (_) =>
                        getIt<CubitFactory>().create<ProductSearchCubit>(),
                  ),
                ],
                child: const ProductListScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'form',
                  builder: (_, state) => BlocProvider(
                    create: (_) =>
                        getIt<CubitFactory>().create<ProductFormCubit>(),
                    child: ProductFormScreen(
                      product: state.extra is Product
                          ? state.extra as Product
                          : null,
                      initialBarcode: state.extra is String
                          ? state.extra as String
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/debt',
              builder: (_, _) => BlocProvider(
                create: (_) => getIt<CubitFactory>().create<DebtorListCubit>(),
                child: const DebtorListScreen(),
              ),
              routes: [
                GoRoute(
                  path: ':debtorId',
                  builder: (_, state) => BlocProvider(
                    create: (_) =>
                        getIt<CubitFactory>().create<DebtorDetailCubit>(),
                    child: DebtorDetailScreen(
                      debtorId: int.parse(state.pathParameters['debtorId']!),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/backup',
      builder: (_, _) => BlocProvider(
        create: (_) => getIt<CubitFactory>().create<BackupCubit>(),
        child: const BackupScreen(),
      ),
    ),
  ],
);
