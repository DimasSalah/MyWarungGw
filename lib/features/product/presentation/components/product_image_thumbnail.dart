import 'dart:io';

import 'package:flutter/material.dart';
import 'package:my_warung/app/injection.dart';
import 'package:my_warung/core/constants/app_colors.dart';
import 'package:my_warung/core/services/product_image_service.dart';

class ProductImageThumbnail extends StatelessWidget {
  const ProductImageThumbnail({super.key, this.imagePath, this.size = 56});

  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (imagePath == null) return _placeholder(context);
    return FutureBuilder<File?>(
      future: getIt<ProductImageService>().resolve(imagePath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) return _placeholder(context);
        return Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size >= 100 ? 22 : 17),
            border: Border.all(color: AppColors.outline),
          ),
          child: Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _placeholder(context),
          ),
        );
      },
    );
  }

  Widget _placeholder(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(size >= 100 ? 22 : 17),
      border: Border.all(color: AppColors.outline),
    ),
    child: Icon(
      Icons.inventory_2_outlined,
      size: size * 0.42,
      color: AppColors.primary,
    ),
  );
}
