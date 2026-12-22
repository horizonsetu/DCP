import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'checkout_view.dart';
import 'checkout_viewmodel.dart';
import 'shop_view.dart';

/// Shop details → checkout. Mounted at '/shop' in AppModule.
class ShopModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/', child: (_, args) => ShopView(shop: args.data as Shop)),
    ChildRoute('/checkout',
        child: (_, args) => CheckoutView(args: args.data as CheckoutArgs)),
  ];
}
