import 'package:flutter_modular/flutter_modular.dart';

import 'availability_view.dart';
import 'cloth_detail_view.dart';
import 'cloth_detail_viewmodel.dart';
import 'intake_view.dart';
import 'new_request_view.dart';
import 'partner_shell_view.dart';
import 'partner_state.dart';
import 'porter_pickup_view.dart';
import 'register_view.dart';
import 'shop_details_view.dart';

/// Shop partner side of the app. Mounted at '/partner' in AppModule.
/// Login + OTP are shared with customers (signup module, "Shop partner" switch).
class PartnerModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/',
        child: (_, args) =>
            PartnerShellView(initialTab: (args.data as int?) ?? 0)),
    ChildRoute('/register',
        child: (_, args) => RegisterView(phone: args.data as String?)),
    ChildRoute('/available', child: (_, __) => const AvailabilityView()),
    ChildRoute('/request',
        child: (_, args) => NewRequestView(order: args.data as PartnerOrder)),
    ChildRoute('/intake',
        child: (_, args) => IntakeView(order: args.data as PartnerOrder)),
    ChildRoute('/cloth',
        child: (_, args) =>
            ClothDetailView(args: args.data as PartnerClothArgs)),
    ChildRoute('/shop', child: (_, __) => const ShopDetailsView()),
    ChildRoute('/porter',
        child: (_, args) => PorterPickupView(order: args.data as PartnerOrder)),
  ];
}
