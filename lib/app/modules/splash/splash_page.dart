import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/constants/secure_storage_constants.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// First screen. Starts the connectivity listener, then routes to home when a
/// token is stored, otherwise to login (same flow as sp-flutter-new).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => SplashPageState();
}

class SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    ApiServices.checkConnectivity(context);

    String? token;
    try {
      token = await Modular.get<SecureStorageServices>()
          .readValue(SecureStorageConstants.token);
    } catch (_) {}

    if (token != null && token.isNotEmpty) {
      final prefs = Modular.get<PreferencesServices>();
      prefs.appUserDetail = await prefs.readUserDetailsInfo();
      Modular.to.navigate(AppRoutes.home);
    } else {
      Modular.to.navigate(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConfig.primaryColor,
      body: Center(
        child: Image.asset(
          'assets/images/logo_full_white.png',
          width: 220,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
