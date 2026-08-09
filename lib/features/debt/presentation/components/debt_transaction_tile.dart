import 'package:flutter/material.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/core/utils/date_formatter.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';

class DebtTransactionTile extends StatelessWidget {
  const DebtTransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  final DebtTransaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isDebt = transaction.type == DebtTransactionType.debt;
    final accent = isDebt ? AppColors.secondaryDark : AppColors.success;
    final container = isDebt
        ? AppColors.secondaryContainer
        : AppColors.successContainer;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: container,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      isDebt ? Icons.add_card_rounded : Icons.payments_outlined,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDebt ? 'Utang bertambah' : 'Pembayaran masuk',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatter.formatDateTime(transaction.date),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Hapus transaksi',
                      style: IconButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                ],
              ),
              if (transaction.note?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.note!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
              const SizedBox(height: 13),
              Row(
                children: [
                  Text(
                    'Nominal',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${isDebt ? '+' : '−'} ${CurrencyFormatter.format(transaction.amount)}',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: accent),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
