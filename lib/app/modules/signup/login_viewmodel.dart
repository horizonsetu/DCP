import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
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
  ApiServices apiServices = Modular.get<ApiServices>();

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

    if (!AppConfig.useSampleData) {
      setBusy(true);
      final response = await apiServices.sendLoginOtp(phone);
      setBusy(false);
      if (response['statusCode']?.toString() != AppConstants.SUCCESS_CODE) {
        return (response['message'] ?? AppConstants.SOMETHING_WENT_WRONG)
            .toString();
      }
    }

    AppState.instance.phone = phone;
    Modular.to.pushNamed(AppRoutes.otp, arguments: OtpArgs(phone, role));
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
