import 'package:flutter/widgets.dart';
import 'package:my_warung/app/injection.dart';
import 'package:my_warung/core/utils/date_formatter.dart';

class AppBootstrapper {
  const AppBootstrapper._();

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await DateFormatter.initialize();
    await configureDependencies();
  }
}
