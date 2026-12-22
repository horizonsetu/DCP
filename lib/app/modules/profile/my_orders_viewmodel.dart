import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/modules/home/home_shell_viewmodel.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Orders tab (and /profile/orders): Active / Past tabs. Rebuilds whenever AppState changes.
/// TODO: load orders from the API when AppConfig.useSampleData is false.
class MyOrdersViewModel extends BaseViewModel {
  MyOrdersViewModel({this.inTabs = false});

  /// true: shown as the Orders tab, so back goes to the Home tab.
  final bool inTabs;
  final _state = AppState.instance;

  bool showPast = false;

  List<Order> get active =>
      _state.orders.where((o) => o.status != OrderStatus.delivered).toList();

  List<Order> get past => [
        ..._state.orders.where((o) => o.status == OrderStatus.delivered),
        ..._state.pastOrders,
      ];

  void init() => _state.addListener(notifyListeners);

  void setTab(bool past) {
    showPast = past;
    notifyListeners();
  }

  /// Same screens as the Orders tab.
  void open(Order o) {
    final route = switch (o.status) {
      OrderStatus.waitingForShop => AppRoutes.requestSent,
      OrderStatus.newDateOffered => AppRoutes.shopReplied,
      OrderStatus.findingShop => AppRoutes.chooseShop,
      _ => AppRoutes.orderTracking,
    };
    Modular.to.pushNamed(route, arguments: o);
  }

  void rate(Order o) => Modular.to.pushNamed(AppRoutes.rateOrder, arguments: o);

  void back() => inTabs ? HomeTabs.open(HomeTabs.home) : Modular.to.pop();

  @override
  void dispose() {
    _state.removeListener(notifyListeners);
    super.dispose();
  }
}
