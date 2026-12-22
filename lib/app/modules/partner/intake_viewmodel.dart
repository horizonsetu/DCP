import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'cloth_detail_viewmodel.dart';
import 'partner_state.dart';

/// P3 · Clothes arrived: 1) OTP from the Porter driver, 2) check each cloth.
/// For orders already at the shop it is a view-only clothes list.
/// TODO: verify the OTP and confirm intake on the API when AppConfig.useSampleData is false.
class IntakeViewModel extends BaseViewModel {
  IntakeViewModel(this.order);

  late ApiServices apiServices = Modular.get<ApiServices>();
  final state = PartnerState.instance;
  final PartnerOrder order;
  final otpController = TextEditingController();

  /// Arriving → do the intake. Other stages → just show the clothes.
  bool get isIntake => order.stage == PartnerStage.arriving;
  bool get showSampleOtp => AppConfig.useSampleData;

  String get otp => otpController.text;
  bool get otpMatched => otp == order.intakeOtp;
  bool get otpWrong => otp.length == 4 && !otpMatched;

  int get verified => order.verifiedCount;
  bool get allVerified => verified == order.count;
  bool get canConfirm => otpMatched && allVerified;

  String get tagRange =>
      '${order.pieces.first.tag} to ${order.pieces.last.tag}';

  void init() => state.addListener(notifyListeners);

  void onOtpChanged() => notifyListeners();

  void openCloth(int i) => Modular.to.pushNamed(AppRoutes.partnerCloth,
      arguments: PartnerClothArgs(order, i, markVerified: isIntake));

  /// Quick tick without opening the cloth.
  void toggleVerified(int i) {
    order.pieces[i].verified = !order.pieces[i].verified;
    notifyListeners();
  }

  void confirm() {
    state.received(order);
    Modular.to.pop();
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    state.removeListener(notifyListeners);
    otpController.dispose();
    super.dispose();
  }
}
