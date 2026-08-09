import 'package:flutter/widgets.dart';
import 'package:my_warung/app/app.dart';
import 'package:my_warung/app/app_bootstrapper.dart';

Future<void> main() async {
  await AppBootstrapper.initialize();
  runApp(const TokoSembakoApp());
}
