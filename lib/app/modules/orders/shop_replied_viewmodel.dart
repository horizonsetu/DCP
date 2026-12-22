import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Shop offered a new delivery date with a message. Customer accepts or picks another shop.
class ShopRepliedViewModel extends BaseViewModel {
  ShopRepliedViewModel(this.order);

  final Order order;

  DateTime get oldDate => order.speed == DeliverySpeed.express
      ? order.pickup.day.add(const Duration(days: 2))
      : order.pickup.day.add(const Duration(days: 5));

  void acceptNewDate() {
    AppState.instance.update(order, OrderStatus.accepted);
    Modular.to.pushReplacementNamed(AppRoutes.orderTracking, arguments: order);
  }

  void chooseAnotherShop() {
    AppState.instance.orders.remove(order);
    AppState.instance.changed();
    Modular.to.popUntil(ModalRoute.withName(AppRoutes.home));
  }
}
