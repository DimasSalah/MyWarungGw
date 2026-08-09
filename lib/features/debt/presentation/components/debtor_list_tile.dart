import 'package:flutter/material.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';

class DebtorListTile extends StatelessWidget {
  const DebtorListTile({super.key, required this.debtor, required this.onTap});

  final Debtor debtor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPaid = debtor.cachedTotalDebt <= 0;
    final initial = debtor.name.trim().isEmpty
        ? '?'
        : debtor.name.trim().substring(0, 1).toUpperCase();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isPaid
                      ? AppColors.successContainer
                      : AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isPaid ? AppColors.success : AppColors.secondaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debtor.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isPaid ? 'Tidak ada utang' : 'Total utang berjalan',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isPaid
                          ? 'LUNAS'
                          : CurrencyFormatter.format(debtor.cachedTotalDebt),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isPaid
                            ? AppColors.success
                            : AppColors.secondaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
