import 'package:flutter/material.dart';

import 'app/core/theme/app_theme.dart';

/// App-wide configuration.
///
/// This replaces `flavors.dart` (class `F`) from sp-flutter-new. DCP is a
/// single app, so there is no `Flavor` enum and no switch: every getter
/// returns one value. Keep the same names as `F` so code ported from
/// sp-flutter-new only needs `F.` → `AppConfig.`.
/// One entry per backend API, so they can go live one by one.
enum LiveApi {
  sendOtp, // POST /auth/otp/send
  verifyOtp, // POST /auth/otp/verify
  addAddress, // POST /customer/addresses
  addresses, // GET /customer/addresses
  updateAddress, // PUT /customer/addresses/{id}
  deleteAddress, // DELETE /customer/addresses/{id}
  home, // GET /customer/home
  profile, // GET /customer/profile
  updateProfile, // PUT /customer/profile
}

class AppConfig {
  AppConfig._();

  static const String title = 'DryClean Pe';

  /// true  → screens use lib/app/core/model/sample_data.dart (no server needed).
  /// false → view models call ApiServices (set baseUrl / endpoints first).
  static const bool useSampleData = true;

  /// APIs the backend has already shipped. These call the server even while
  /// [useSampleData] is true; add each one here as it goes live, and drop
  /// this set once [useSampleData] is false.
  static const Set<LiveApi> liveApis = {
    LiveApi.sendOtp,
    LiveApi.verifyOtp,
    LiveApi.addAddress,
    LiveApi.addresses,
    LiveApi.updateAddress,
    LiveApi.deleteAddress,
    LiveApi.home,
    LiveApi.profile,
    LiveApi.updateProfile,
  };

  /// Tests only: use these instead of [liveApis] (null = normal).
  @visibleForTesting
  static Set<LiveApi>? debugLiveApis;

  /// True → call the server for [api]; false → use sample data.
  static bool isLive(LiveApi api) =>
      !useSampleData || (debugLiveApis ?? liveApis).contains(api);

  static const String supportEmail = 'support@drycleanpe.com'; // TODO: confirm

  /// Server host. Switch environments by changing the active line,
  /// the same way it is done in `F.baseUrl` in sp-flutter-new.
  static String get baseUrl {
    // return 'https://dev-api.drycleanpe.com'; // DEV
    // return 'https://uat-api.drycleanpe.com'; // UAT
    return 'https://app.drycleanpe.com'; // LIVE
  }

  /// Path appended to [baseUrl] for REST calls (see `endPoint` in api_services.dart).
  static const String apiPath = '/api/v1';

  static const String splashScreen = 'assets/images/logo_full.png';

  static Color get primaryColor => AppColors.navy;
  static Color get secondaryColor => AppColors.saffron;

  /// Release signing SHA-256, used by the (disabled) integrity check,
  /// same as `F.signingFingerprint`.
  static const String signingFingerprint = '';
}
