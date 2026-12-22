import 'package:flutter/material.dart';

import 'app/core/theme/app_theme.dart';

/// App-wide configuration.
///
/// This replaces `flavors.dart` (class `F`) from sp-flutter-new. DCP is a
/// single app, so there is no `Flavor` enum and no switch: every getter
/// returns one value. Keep the same names as `F` so code ported from
/// sp-flutter-new only needs `F.` → `AppConfig.`.
class AppConfig {
  AppConfig._();

  static const String title = 'DryClean Pe';

  /// true  → screens use lib/app/core/model/sample_data.dart (no server needed).
  /// false → view models call ApiServices (set baseUrl / endpoints first).
  static const bool useSampleData = true;

  static const String supportEmail = 'support@drycleanpe.com'; // TODO: confirm

  /// Server host. Switch environments by changing the active line,
  /// the same way it is done in `F.baseUrl` in sp-flutter-new.
  static String get baseUrl {
    // return 'https://dev-api.drycleanpe.com'; // DEV
    // return 'https://uat-api.drycleanpe.com'; // UAT
    return 'https://api.drycleanpe.com'; // TODO: set the real DCP API host
  }

  /// Path appended to [baseUrl] for REST calls (see `endPoint` in api_services.dart).
  static const String apiPath = '/api/v1'; // TODO: confirm with backend

  static const String splashScreen = 'assets/images/logo_full.png';

  static Color get primaryColor => AppColors.navy;
  static Color get secondaryColor => AppColors.saffron;

  /// Release signing SHA-256, used by the (disabled) integrity check,
  /// same as `F.signingFingerprint`.
  static const String signingFingerprint = '';
}
