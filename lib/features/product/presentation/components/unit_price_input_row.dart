import 'package:flutter/material.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/utils/currency_formatter.dart';
import 'package:my_warung/features/product/domain/entities/product_unit_price.dart';

class UnitPriceInputRow extends StatelessWidget {
  const UnitPriceInputRow({
    super.key,
    required this.unit,
    required this.onChanged,
    required this.onRemove,
    required this.canRemove,
    required this.number,
  });

  final ProductUnitPrice unit;
  final void Function({String? label, String? price}) onChanged;
  final VoidCallback onRemove;
  final bool canRemove;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Harga $number',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Hapus harga $number',
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    backgroundColor: AppColors.dangerContainer,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: unit.label,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama satuan',
              hintText: 'Contoh: Pcs, botol, dus',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Nama satuan wajib diisi'
                : null,
            onChanged: (value) => onChanged(label: value),
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: CurrencyFormatter.formatInput(unit.price),
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            style: Theme.of(context).textTheme.titleMedium,
            decoration: const InputDecoration(
              labelText: 'Harga jual',
              hintText: '0',
              prefixText: 'Rp ',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
            validator: (value) => CurrencyFormatter.parseInput(value ?? '') <= 0
                ? 'Harga harus lebih dari Rp 0'
                : null,
            onChanged: (value) => onChanged(price: value),
          ),
        ],
      ),
    );
  }
}
