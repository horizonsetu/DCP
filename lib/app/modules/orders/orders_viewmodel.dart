import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Orders tab. Rebuilds whenever AppState changes.
/// TODO: load orders from the API when AppConfig.useSampleData is false.
class OrdersViewModel extends BaseViewModel {
  ApiServices apiServices = Modular.get<ApiServices>();

  List<Order> get orders => AppState.instance.orders;

  void init() => AppState.instance.addListener(notifyListeners);

  void openOrder(Order o) {
    final route = switch (o.status) {
      OrderStatus.waitingForShop => AppRoutes.requestSent,
      OrderStatus.newDateOffered => AppRoutes.shopReplied,
      OrderStatus.findingShop => AppRoutes.chooseShop,
      _ => AppRoutes.orderTracking,
    };
    Modular.to.pushNamed(route, arguments: o);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(notifyListeners);
    super.dispose();
  }
}
