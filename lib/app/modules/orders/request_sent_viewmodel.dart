import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Waiting for the shop to Accept / Decline / Offer a new date.
/// The "Demo" actions stand in for the shop's reply (it will come from your backend / push).
class RequestSentViewModel extends BaseViewModel {
  RequestSentViewModel(this.order);

  final Order order;
  Duration left = Sample.shopReplyWindow;
  Duration get replyWindow => Sample.shopReplyWindow;
  Timer? _timer;

  void init() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (left.inSeconds <= 1) {
        t.cancel();
        noReply();
      }
      left -= const Duration(seconds: 1);
      notifyListeners();
    });
  }

  void accept() {
    _timer?.cancel();
    AppState.instance.update(order, OrderStatus.accepted);
    Modular.to.pushReplacementNamed(AppRoutes.orderTracking, arguments: order);
  }

  void offerNewDate() {
    _timer?.cancel();
    order.offeredDate = order.pickup.day.add(const Duration(days: 6));
    order.shopMessage =
        'Sorry, we have many wedding orders this week. I will deliver your clothes one day later.';
    AppState.instance.update(order, OrderStatus.newDateOffered);
    Modular.to.pushReplacementNamed(AppRoutes.shopReplied, arguments: order);
  }

  /// Decline or no reply → "Choose another shop" (money stays with the order).
  void noReply({bool declined = false}) {
    _timer?.cancel();
    order.shopDeclined = declined;
    AppState.instance.update(order, OrderStatus.findingShop);
    Modular.to.pushReplacementNamed(AppRoutes.chooseShop, arguments: order);
  }

  void cancelRequest() {
    _timer?.cancel();
    AppState.instance.remove(order);
    backToHome();
  }

  void backToHome() => Modular.to.popUntil(ModalRoute.withName(AppRoutes.home));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
