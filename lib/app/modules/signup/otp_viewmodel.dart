import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'package:dryclean_pe_customer/app/modules/partner/partner_state.dart';

import 'login_view.dart';

/// Route arguments for AppRoutes.otp.
class OtpArgs {
  const OtpArgs(this.phone,
      [this.role = Role.customer,
      this.resendIn = OtpSendResult.defaultResendIn]);
  final String phone;
  final Role role;

  /// Seconds before "Resend code", from the send-OTP response.
  final int resendIn;
  bool get isPartner => role == Role.shopPartner;
}

class OtpViewModel extends BaseViewModel {
  OtpViewModel(OtpArgs args)
      : phone = args.phone,
        role = args.role,
        seconds = args.resendIn;

  late ApiServices apiServices = Modular.get<ApiServices>();

  final String phone;
  final Role role;
  bool get isPartner => role == Role.shopPartner;
  final codeController = TextEditingController();
  int seconds;
  Timer? _timer;

  bool get canVerify => codeController.text.length == 6 && !isBusy;

  void init() => _startTimer();

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) return t.cancel();
      seconds--;
      notifyListeners();
    });
  }

  void onCodeChanged() => notifyListeners();

  /// Returns a message to show (sent / error).
  Future<String?> resend() async {
    if (seconds > 0 || isBusy) return null;
    var wait = OtpSendResult.defaultResendIn;
    if (AppConfig.isLive(LiveApi.sendOtp)) {
      setBusy(true);
      final result = await apiServices.sendLoginOtp(phone, role: role.apiValue);
      setBusy(false);
      if (!result.ok) return result.message;
      wait = result.resendIn;
    }
    seconds = wait;
    notifyListeners();
    _startTimer();
    return 'A new code was sent to +91 $phone';
  }

  /// Returns a message to show, or null when logged in.
  Future<String?> verify() async {
    if (!AppConfig.useSampleData) {
      setBusy(true);
      final response =
          await apiServices.verifyLoginOtp(phone, codeController.text);
      setBusy(false);
      if (response['statusCode']?.toString() != AppConstants.SUCCESS_CODE) {
        return (response['message'] ?? AppConstants.SOMETHING_WENT_WRONG)
            .toString();
      }
    }
    // Sample mode: any 6 digits work.
    if (isPartner) {
      PartnerState.instance.phone = phone;
      Modular.to.navigate(AppRoutes.partnerAvailability);
    } else {
      Modular.to.navigate(AppRoutes.home);
    }
    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    codeController.dispose();
    super.dispose();
  }
}
