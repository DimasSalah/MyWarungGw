import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/widgets/app_animated_content.dart';
import 'package:my_warung/core/widgets/app_empty_state.dart';
import 'package:my_warung/core/widgets/app_loading_indicator.dart';
import 'package:my_warung/core/widgets/app_page_title.dart';
import 'package:my_warung/core/widgets/app_search_bar.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/presentation/components/product_result_card.dart';
import 'package:my_warung/features/product/presentation/cubit/product_list_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_list_state.dart';
import 'package:my_warung/features/product/presentation/cubit/product_search_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_search_state.dart';
import 'package:my_warung/features/scanner/presentation/components/barcode_scanner_sheet.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductListCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warung Saya'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton.filledTonal(
              onPressed: () => context.push('/backup'),
              icon: const Icon(Icons.cloud_upload_outlined),
              tooltip: 'Backup data',
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Produk'),
      ),
      body: Column(
        children: [
          const AppPageTitle(
            title: 'Daftar Produk',
            subtitle: 'Cari harga atau pindai barcode',
            icon: Icons.inventory_2_rounded,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: AppSearchBar(
              controller: _searchController,
              hintText: 'Ketik nama produk...',
              onChanged: context.read<ProductSearchCubit>().searchByName,
              suffixIcon: Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton.filled(
                  onPressed: () => _scanBarcode(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  tooltip: 'Scan barcode',
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductSearchCubit, ProductSearchState>(
              builder: (context, searchState) {
                final content =
                    searchState.status != ProductSearchStatus.initial
                    ? _searchResult(context, searchState)
                    : BlocBuilder<ProductListCubit, ProductListState>(
                        builder: _catalog,
                      );
                return AppAnimatedContent(child: content);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _catalog(BuildContext context, ProductListState state) {
    switch (state.status) {
      case ProductListStatus.loading:
        return const AppLoadingIndicator(key: ValueKey('product-loading'));
      case ProductListStatus.failure:
        return AppEmptyState(
          key: const ValueKey('product-failure'),
          title: 'Produk gagal dimuat',
          icon: Icons.cloud_off_outlined,
          message: state.message ?? 'Silakan coba muat ulang data produk.',
          action: FilledButton.icon(
            onPressed: context.read<ProductListCubit>().load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        );
      case ProductListStatus.empty:
        return AppEmptyState(
          key: const ValueKey('product-empty'),
          title: 'Belum ada produk',
          icon: Icons.add_business_outlined,
          message: 'Tambahkan produk pertama agar harga mudah dicari.',
          action: FilledButton.icon(
            onPressed: () => _openProductForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Produk'),
          ),
        );
      case ProductListStatus.loaded:
        return _productList(
          context,
          state.products,
          title: 'Semua produk',
          refreshable: true,
        );
    }
  }

  Widget _searchResult(BuildContext context, ProductSearchState state) {
    switch (state.status) {
      case ProductSearchStatus.initial:
        return const SizedBox.shrink(key: ValueKey('search-initial'));
      case ProductSearchStatus.loading:
        return const AppLoadingIndicator(
          key: ValueKey('search-loading'),
          message: 'Mencari produk...',
        );
      case ProductSearchStatus.empty:
        return AppEmptyState(
          key: const ValueKey('search-empty'),
          title: 'Produk tidak ditemukan',
          icon: Icons.search_off_rounded,
          message: 'Periksa kembali nama produk atau coba scan barcode.',
          action: OutlinedButton.icon(
            onPressed: () => _clearSearch(context),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Hapus Pencarian'),
          ),
        );
      case ProductSearchStatus.failure:
        return AppEmptyState(
          key: const ValueKey('search-failure'),
          title: 'Pencarian gagal',
          icon: Icons.error_outline_rounded,
          message: state.message ?? 'Silakan ulangi pencarian.',
        );
      case ProductSearchStatus.loaded:
        return _productList(context, state.results, title: 'Hasil pencarian');
    }
  }

  Widget _productList(
    BuildContext context,
    List<Product> products, {
    required String title,
    bool refreshable = false,
  }) {
    Widget list = ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 126),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Dismissible(
          key: ValueKey(product.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmDelete(context),
          onDismissed: (_) async {
            await context.read<ProductListCubit>().delete(product.id!);
            if (context.mounted) _clearSearch(context);
          },
          background: Container(
            alignment: Alignment.centerRight,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.only(right: 28),
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.white),
                SizedBox(height: 3),
                Text(
                  'Hapus',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          child: ProductResultCard(
            product: product,
            onTap: () => _openProductForm(context, product),
          ),
        );
      },
    );
    if (refreshable) {
      list = RefreshIndicator(
        onRefresh: context.read<ProductListCubit>().load,
        child: list,
      );
    }
    return Column(
      key: ValueKey('$title-${products.length}'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 2, 17, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceStrong,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${products.length} produk',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: list),
      ],
    );
  }

  Future<void> _scanBarcode(BuildContext context) async {
    final barcode = await BarcodeScannerSheet.show(context);
    if (!context.mounted || barcode == null) return;
    final searchCubit = context.read<ProductSearchCubit>();
    final product = await searchCubit.searchByBarcode(barcode);
    if (!context.mounted || product != null) return;
    if (searchCubit.state.status == ProductSearchStatus.empty) {
      await _openProductForm(context, barcode);
    }
  }

  Future<void> _openProductForm(BuildContext context, [Object? extra]) async {
    final saved = await context.push<bool>('/products/form', extra: extra);
    if (!context.mounted || saved != true) return;
    _clearSearch(context);
    await context.read<ProductListCubit>().load();
  }

  void _clearSearch(BuildContext context) {
    _searchController.clear();
    context.read<ProductSearchCubit>().clear();
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
              size: 34,
            ),
            title: const Text('Hapus produk?'),
            content: const Text(
              'Produk, seluruh harga, dan foto terkait akan dihapus permanen.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
