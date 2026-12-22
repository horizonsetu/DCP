import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

class OtpViewModel extends BaseViewModel {
  OtpViewModel(this.phone);

  ApiServices apiServices = Modular.get<ApiServices>();

  final String phone;
  final codeController = TextEditingController();
  int seconds = 30;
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

  Future<void> resend() async {
    seconds = 30;
    notifyListeners();
    _startTimer();
    if (!AppConfig.useSampleData) await apiServices.sendLoginOtp(phone);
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
    Modular.to.navigate(AppRoutes.home);
    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    codeController.dispose();
    super.dispose();
  }
}
