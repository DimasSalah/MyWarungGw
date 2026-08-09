import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/core/widgets/app_animated_content.dart';
import 'package:my_warung/core/widgets/app_empty_state.dart';
import 'package:my_warung/core/widgets/app_loading_indicator.dart';
import 'package:my_warung/core/widgets/app_page_title.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/debt/presentation/components/debt_transaction_tile.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_detail_cubit.dart';
import 'package:my_warung/features/debt/presentation/cubit/debtor_detail_state.dart';

class DebtorDetailScreen extends StatefulWidget {
  const DebtorDetailScreen({super.key, required this.debtorId});

  final int debtorId;

  @override
  State<DebtorDetailScreen> createState() => _DebtorDetailScreenState();
}

class _DebtorDetailScreenState extends State<DebtorDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DebtorDetailCubit>().load(widget.debtorId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pelanggan')),
      body: BlocBuilder<DebtorDetailCubit, DebtorDetailState>(
        builder: (context, state) =>
            AppAnimatedContent(child: _content(context, state)),
      ),
    );
  }

  Widget _content(BuildContext context, DebtorDetailState state) {
    if (state.status == DebtorDetailStatus.loading) {
      return const AppLoadingIndicator(key: ValueKey('detail-loading'));
    }
    if (state.status != DebtorDetailStatus.loaded || state.detail == null) {
      return AppEmptyState(
        key: const ValueKey('detail-empty'),
        title: 'Pelanggan tidak ditemukan',
        icon: Icons.person_off_outlined,
        message: state.message ?? 'Data pelanggan tidak dapat dibuka.',
      );
    }

    final detail = state.detail!;
    return ListView(
      key: ValueKey('detail-${detail.transactions.length}'),
      padding: const EdgeInsets.only(bottom: 126),
      children: [
        AppPageTitle(
          title: detail.debtor.name,
          subtitle: 'Rincian utang dan pembayaran',
          icon: Icons.person_rounded,
        ),
        _BalanceCard(amount: detail.debtor.cachedTotalDebt),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      _editTransaction(context, DebtTransactionType.debt),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add_card_rounded),
                  label: const Text('Tambah Utang'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _editTransaction(context, DebtTransactionType.payment),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.success,
                    side: const BorderSide(color: AppColors.success),
                  ),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Catat Bayar'),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 0, 17, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Riwayat transaksi',
                  style: Theme.of(context).textTheme.titleMedium,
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
                  '${detail.transactions.length} catatan',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
        if (detail.transactions.isEmpty)
          const AppEmptyState(
            title: 'Belum ada transaksi',
            message: 'Tambah utang atau catat pembayaran pertama.',
            icon: Icons.receipt_long_outlined,
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: detail.transactions
                  .map(
                    (transaction) => DebtTransactionTile(
                      transaction: transaction,
                      onTap: () => _editTransaction(
                        context,
                        transaction.type,
                        existing: transaction,
                      ),
                      onDelete: () => _deleteTransaction(context, transaction),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Future<void> _editTransaction(
    BuildContext context,
    DebtTransactionType type, {
    DebtTransaction? existing,
  }) async {
    var amountInput = CurrencyFormatter.formatInput(existing?.amount ?? 0);
    var noteInput = existing?.note ?? '';
    final isDebt = type == DebtTransactionType.debt;
    final result = await showDialog<_TransactionDraft>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          isDebt ? Icons.add_card_rounded : Icons.payments_outlined,
          color: isDebt ? AppColors.secondary : AppColors.success,
          size: 38,
        ),
        title: Text(
          existing == null
              ? (isDebt ? 'Tambah Utang' : 'Catat Pembayaran')
              : 'Ubah Transaksi',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isDebt
                  ? 'Masukkan jumlah utang yang ditambahkan.'
                  : 'Masukkan jumlah pembayaran yang diterima.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            TextFormField(
              initialValue: amountInput,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              style: Theme.of(context).textTheme.titleMedium,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                hintText: '0',
                prefixText: 'Rp ',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              onChanged: (value) => amountInput = value,
            ),
            const SizedBox(height: 13),
            TextFormField(
              initialValue: noteInput,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Contoh: Belanja tanggal 10',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              onChanged: (value) => noteInput = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: isDebt ? AppColors.secondary : AppColors.success,
            ),
            onPressed: () => Navigator.pop(
              dialogContext,
              _TransactionDraft(
                amount: CurrencyFormatter.parseInput(amountInput),
                note: noteInput,
              ),
            ),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    final message = await context.read<DebtorDetailCubit>().saveTransaction(
      DebtTransaction(
        id: existing?.id,
        debtorId: widget.debtorId,
        type: type,
        amount: result.amount,
        note: result.note.trim().isEmpty ? null : result.note.trim(),
        date: existing?.date ?? DateTime.now().toUtc(),
      ),
    );
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    DebtTransaction transaction,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
              size: 36,
            ),
            title: const Text('Hapus transaksi?'),
            content: const Text(
              'Saldo utang pelanggan akan dihitung ulang.',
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
    if (!confirmed || !context.mounted) return;
    final message = await context.read<DebtorDetailCubit>().deleteTransaction(
      transaction.id!,
      widget.debtorId,
    );
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final isPaid = amount <= 0;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPaid
              ? const [AppColors.primaryDark, AppColors.primary]
              : const [AppColors.secondaryDark, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isPaid ? AppColors.primary : AppColors.secondary)
                .withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPaid ? 'Status saat ini' : 'Sisa utang saat ini',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isPaid ? 'LUNAS' : CurrencyFormatter.format(amount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isPaid
                  ? Icons.check_circle_outline_rounded
                  : Icons.wallet_rounded,
              color: Colors.white,
              size: 31,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionDraft {
  const _TransactionDraft({required this.amount, required this.note});

  final double amount;
  final String note;
}
