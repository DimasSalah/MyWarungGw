import 'package:flutter/material.dart';
import 'package:my_warung/app/router.dart';
import 'package:my_warung/core/theme/app_theme.dart';

class TokoSembakoApp extends StatelessWidget {
  const TokoSembakoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Toko Sembako',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
