import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/constants/secure_storage_constants.dart';
import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:dryclean_pe_customer/app/modules/partner/partner_state.dart';
import 'package:dryclean_pe_customer/app/modules/signup/login_view.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// First screen. Starts the connectivity listener, then routes to home (or the
/// partner home) when a token is stored, otherwise to login (same flow as sp-flutter-new).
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
    String? role;
    try {
      final storage = Modular.get<SecureStorageServices>();
      token = await storage.readValue(SecureStorageConstants.token);
      role = await storage.readValue(SecureStorageConstants.role);
    } catch (_) {}

    if (token != null && token.isNotEmpty) {
      final prefs = Modular.get<PreferencesServices>();
      prefs.appUserDetail = await prefs.readUserDetailsInfo();
      final isPartner = role == Role.shopPartner.apiValue;
      final cached = prefs.appUserDetail;
      if (cached is Map && cached.isNotEmpty) {
        final user = AuthUser.fromJson(cached);
        isPartner
            ? PartnerState.instance.applyUser(user)
            : AppState.instance.applyUser(user);
      }
      Modular.to.navigate(isPartner ? AppRoutes.partnerHome : AppRoutes.home);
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
