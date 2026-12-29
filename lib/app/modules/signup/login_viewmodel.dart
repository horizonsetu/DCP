import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'login_view.dart';
import 'otp_viewmodel.dart';

class LoginViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();

  final phoneController = TextEditingController();
  Role role = Role.customer;

  bool get isValid => phoneController.text.length == 10;

  void setRole(Role value) {
    role = value;
    notifyListeners();
  }

  void onPhoneChanged() => notifyListeners();

  /// Returns a message to show, or null when we moved on to the OTP screen.
  Future<String?> getOtp() async {
    final phone = phoneController.text;

    var resendIn = OtpSendResult.defaultResendIn;
    if (AppConfig.isLive(LiveApi.sendOtp)) {
      setBusy(true);
      final result = await apiServices.sendLoginOtp(phone, role: role.apiValue);
      setBusy(false);
      if (!result.ok) return result.message;
      resendIn = result.resendIn;
    }

    AppState.instance.phone = phone;
    Modular.to
        .pushNamed(AppRoutes.otp, arguments: OtpArgs(phone, role, resendIn));
    return null;
  }

  /// "New shop on DryClean Pe?" → partner sign-up form.
  void registerPartner() => Modular.to.pushNamed(AppRoutes.partnerRegister,
      arguments: phoneController.text.isEmpty ? null : phoneController.text);

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
