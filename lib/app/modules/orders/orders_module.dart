import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'choose_shop_view.dart';
import 'order_tracking_view.dart';
import 'rate_order_view.dart';
import 'request_sent_view.dart';
import 'shop_replied_view.dart';

/// Order flow after checkout. Mounted at '/orders' in AppModule.
/// The orders list itself (MyOrdersView) is the Orders tab inside HomeShellView.
class OrdersModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/requestsent',
        child: (_, args) => RequestSentView(order: args.data as Order)),
    ChildRoute('/shopreplied',
        child: (_, args) => ShopRepliedView(order: args.data as Order)),
    ChildRoute('/chooseshop',
        child: (_, args) => ChooseShopView(order: args.data as Order)),
    ChildRoute('/tracking',
        child: (_, args) => OrderTrackingView(order: args.data as Order)),
    ChildRoute('/rate',
        child: (_, args) => RateOrderView(order: args.data as Order)),
  ];
}
