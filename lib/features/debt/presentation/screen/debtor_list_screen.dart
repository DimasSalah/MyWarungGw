import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/core/widgets/app_animated_content.dart';
import 'package:my_warung/core/widgets/app_empty_state.dart';
import 'package:my_warung/core/widgets/app_loading_indicator.dart';
import 'package:my_warung/core/widgets/app_page_title.dart';
import 'package:my_warung/core/widgets/app_search_bar.dart';
import 'package:my_warung/features/debt/presentation/components/debtor_list_tile.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_list_cubit.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_list_state.dart';

class DebtorListScreen extends StatefulWidget {
  const DebtorListScreen({super.key});

  @override
  State<DebtorListScreen> createState() => _DebtorListScreenState();
}

class _DebtorListScreenState extends State<DebtorListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DebtorListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warung Saya'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: PopupMenuButton<DebtorSort>(
              tooltip: 'Urutkan pelanggan',
              icon: const Icon(Icons.sort_rounded),
              onSelected: context.read<DebtorListCubit>().setSort,
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: DebtorSort.name,
                  child: ListTile(
                    leading: Icon(Icons.sort_by_alpha_rounded),
                    title: Text('Urutkan nama'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: DebtorSort.totalDebt,
                  child: ListTile(
                    leading: Icon(Icons.trending_up_rounded),
                    title: Text('Utang terbesar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebtorDialog(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah Pelanggan'),
      ),
      body: Column(
        children: [
          const AppPageTitle(
            title: 'Catatan Utang',
            subtitle: 'Pantau utang pelanggan dengan mudah',
            icon: Icons.receipt_long_rounded,
          ),
          Expanded(
            child: BlocBuilder<DebtorListCubit, DebtorListState>(
              builder: (context, state) =>
                  AppAnimatedContent(child: _content(context, state)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, DebtorListState state) {
    if (state.status == DebtorListStatus.loading) {
      return const AppLoadingIndicator(key: ValueKey('debtor-loading'));
    }
    if (state.status == DebtorListStatus.failure) {
      return AppEmptyState(
        key: const ValueKey('debtor-failure'),
        title: 'Catatan gagal dimuat',
        icon: Icons.cloud_off_outlined,
        message: state.message ?? 'Silakan coba muat ulang catatan utang.',
        action: FilledButton.icon(
          onPressed: context.read<DebtorListCubit>().load,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Coba Lagi'),
        ),
      );
    }
    if (state.status == DebtorListStatus.empty) {
      return AppEmptyState(
        key: const ValueKey('debtor-empty'),
        title: 'Belum ada pelanggan',
        icon: Icons.people_outline_rounded,
        message: 'Tambahkan pelanggan untuk mulai mencatat utang.',
        action: FilledButton.icon(
          onPressed: () => _showAddDebtorDialog(context),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Tambah Pelanggan'),
        ),
      );
    }

    final debtors = state.visibleDebtors;
    final totalDebt = state.debtors.fold<double>(
      0,
      (total, debtor) => total + debtor.cachedTotalDebt,
    );
    return Column(
      key: ValueKey('debtor-loaded-${debtors.length}'),
      children: [
        _DebtOverview(
          totalDebt: totalDebt,
          customerCount: state.debtors.length,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 13),
          child: AppSearchBar(
            hintText: 'Cari nama pelanggan...',
            onChanged: context.read<DebtorListCubit>().setQuery,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 0, 17, 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Daftar pelanggan',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                '${debtors.length} orang',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: debtors.isEmpty
              ? const AppEmptyState(
                  title: 'Pelanggan tidak ditemukan',
                  message: 'Periksa kembali nama yang dicari.',
                  icon: Icons.person_search_outlined,
                )
              : RefreshIndicator(
                  onRefresh: context.read<DebtorListCubit>().load,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 126),
                    itemCount: debtors.length,
                    itemBuilder: (_, index) => DebtorListTile(
                      debtor: debtors[index],
                      onTap: () async {
                        await context.push('/debt/${debtors[index].id}');
                        if (!context.mounted) return;
                        context.read<DebtorListCubit>().load();
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _showAddDebtorDialog(BuildContext context) async {
    var nameInput = '';
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.person_add_alt_1_rounded,
          color: AppColors.primary,
          size: 38,
        ),
        title: const Text('Tambah Pelanggan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Masukkan nama pelanggan yang akan dicatat utangnya.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            TextField(
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama pelanggan',
                hintText: 'Contoh: Ibu Siti',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              onChanged: (value) => nameInput = value,
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, nameInput),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name == null || !context.mounted) return;
    final message = await context.read<DebtorListCubit>().addDebtor(name);
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _DebtOverview extends StatelessWidget {
  const _DebtOverview({required this.totalDebt, required this.customerCount});

  final double totalDebt;
  final int customerCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33176448),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total utang berjalan',
                  style: TextStyle(
                    color: Color(0xFFD9F3E7),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.format(totalDebt),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  '$customerCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Pelanggan',
                  style: TextStyle(
                    color: Color(0xFFD9F3E7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
