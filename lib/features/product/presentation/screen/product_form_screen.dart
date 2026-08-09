import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/widgets/app_section_card.dart';
import 'package:my_warung/features/product/domain/entities/product.dart';
import 'package:my_warung/features/product/presentation/components/product_image_thumbnail.dart';
import 'package:my_warung/features/product/presentation/components/unit_price_input_row.dart';
import 'package:my_warung/features/product/presentation/cubit/product_form_cubit.dart';
import 'package:my_warung/features/product/presentation/cubit/product_form_state.dart';
import 'package:my_warung/features/scanner/presentation/components/barcode_scanner_sheet.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.initialBarcode});

  final Product? product;
  final String? initialBarcode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _barcodeController;

  @override
  void initState() {
    super.initState();
    final initialBarcode =
        widget.product?.barcode ?? widget.initialBarcode ?? '';
    _barcodeController = TextEditingController(text: initialBarcode);
    context.read<ProductFormCubit>().initialize(widget.product);
    if (widget.product == null && widget.initialBarcode != null) {
      context.read<ProductFormCubit>().setBarcode(widget.initialBarcode!);
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ProductFormStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? 'Gagal menyimpan produk.')),
          );
        }
        if (state.status == ProductFormStatus.success) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductFormCubit>();
        final isSaving = state.status == ProductFormStatus.saving;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.isEditingExisting ? 'Ubah Produk' : 'Produk Baru',
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 130),
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryContainer),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Isi nama dan harga produk. Foto serta barcode boleh dikosongkan.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSectionCard(
                  title: 'Foto produk',
                  subtitle: 'Foto membantu produk lebih cepat dikenali',
                  icon: Icons.photo_camera_outlined,
                  child: Column(
                    children: [
                      Center(child: _imagePreview(state)),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: isSaving
                                ? null
                                : () => _pickImage(context, ImageSource.camera),
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('Ambil Foto'),
                          ),
                          OutlinedButton.icon(
                            onPressed: isSaving
                                ? null
                                : () =>
                                      _pickImage(context, ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Pilih Galeri'),
                          ),
                          if (state.imageDraftPath != null ||
                              (widget.product?.imagePath != null &&
                                  !state.removeImage))
                            TextButton.icon(
                              onPressed: isSaving ? null : cubit.removeImage,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Hapus Foto'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSectionCard(
                  title: 'Informasi produk',
                  subtitle: 'Gunakan nama yang mudah dicari',
                  icon: Icons.inventory_2_outlined,
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: state.name,
                        enabled: !isSaving,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama produk',
                          hintText: 'Contoh: Minyak goreng 1 liter',
                          prefixIcon: Icon(Icons.sell_outlined),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Nama produk wajib diisi'
                            : null,
                        onChanged: cubit.setName,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _barcodeController,
                        enabled: !isSaving,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Barcode (opsional)',
                          hintText: 'Ketik atau scan barcode',
                          prefixIcon: const Icon(Icons.qr_code_2_rounded),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(6),
                            child: IconButton.filledTonal(
                              icon: const Icon(Icons.qr_code_scanner_rounded),
                              tooltip: 'Scan barcode',
                              onPressed: isSaving
                                  ? null
                                  : () => _scanBarcode(cubit),
                            ),
                          ),
                        ),
                        onChanged: cubit.setBarcode,
                      ),
                    ],
                  ),
                ),
                AppSectionCard(
                  title: 'Daftar harga',
                  subtitle: 'Tambahkan harga untuk setiap satuan penjualan',
                  icon: Icons.payments_outlined,
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < state.unitPrices.length;
                        index++
                      )
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: index == state.unitPrices.length - 1
                                ? 0
                                : 12,
                          ),
                          child: UnitPriceInputRow(
                            key: ValueKey('price-$index'),
                            number: index + 1,
                            unit: state.unitPrices[index],
                            canRemove: state.unitPrices.length > 1,
                            onChanged: ({label, price}) => cubit.updateUnit(
                              index,
                              label: label,
                              price: price,
                            ),
                            onRemove: () => cubit.removeUnit(index),
                          ),
                        ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: isSaving ? null : cubit.addUnit,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text('Tambah Harga Lain'),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: isSaving
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              cubit.submit();
                            }
                          },
                    icon: isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(isSaving ? 'Menyimpan...' : 'Simpan Produk'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _imagePreview(ProductFormState state) {
    final image = state.imageDraftPath != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.file(
              File(state.imageDraftPath!),
              width: 176,
              height: 176,
              fit: BoxFit.cover,
            ),
          )
        : ProductImageThumbnail(
            imagePath: state.removeImage ? null : widget.product?.imagePath,
            size: 176,
          );
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: AppColors.outline),
      ),
      child: image,
    );
  }

  Future<void> _scanBarcode(ProductFormCubit cubit) async {
    final barcode = await BarcodeScannerSheet.show(context);
    if (barcode == null || !mounted) return;
    final existing = await cubit.useScannedBarcode(barcode);
    if (!mounted) return;
    if (existing == null) {
      _barcodeController.text = barcode;
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.info_outline_rounded,
          color: AppColors.secondary,
          size: 36,
        ),
        title: const Text('Barcode sudah terdaftar'),
        content: Text(
          'Barcode ini sudah dipakai oleh ${existing.name}.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (image != null && context.mounted) {
      context.read<ProductFormCubit>().setImageDraft(image.path);
    }
  }
}
