import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Live order status. Rebuilds whenever AppState changes.
class OrderTrackingViewModel extends BaseViewModel {
  OrderTrackingViewModel(this.order);

  final Order order;

  void init() => AppState.instance.addListener(notifyListeners);

  /// DEMO ONLY: in the real app these updates come from Porter / the shop (API + push).
  void nextStep() => AppState.instance
      .update(order, OrderStatus.values[order.status.index + 1]);

  void rateOrder() =>
      Modular.to.pushReplacementNamed(AppRoutes.rateOrder, arguments: order);

  @override
  void dispose() {
    AppState.instance.removeListener(notifyListeners);
    super.dispose();
  }
}
