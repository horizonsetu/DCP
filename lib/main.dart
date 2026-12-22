import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'app/app_module.dart';
import 'app/app_widget.dart';
import 'app/core/services/hive_service.dart';

/// Start-up, same order as sp-flutter-new (main_<flavor>.dart) minus the
/// flavor and Firebase/Intercom setup.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await HiveService.init();

  runZonedGuarded(
    () => runApp(const DryCleanPeApp()),
    (error, stack) {
      // TODO: report to Crashlytics once Firebase is added.
      debugPrint('Uncaught error: $error\n$stack');
    },
    zoneSpecification: ZoneSpecification(
      // Silence print() (incl. Dio's LogInterceptor) in release builds.
      print: (self, parent, zone, line) {
        if (!kReleaseMode) parent.print(zone, line);
      },
    ),
  );
}

/// Root widget: flutter_modular app with the global module.
class DryCleanPeApp extends StatelessWidget {
  const DryCleanPeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ModularApp(module: AppModule(), child: const AppWidget());
  }
}
