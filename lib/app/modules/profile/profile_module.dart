import 'package:flutter_modular/flutter_modular.dart';

import 'edit_address_view.dart';
import 'edit_profile_view.dart';
import 'help_support_view.dart';
import 'my_orders_view.dart';
import 'pin_location_view.dart';
import 'pin_location_viewmodel.dart';
import 'saved_addresses_view.dart';
import 'saved_addresses_viewmodel.dart';

/// Pages opened from the Profile tab. Mounted at '/profile' in AppModule.
/// They are pushed on top of HomeShellView, so the bottom tabs are not shown.
class ProfileModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/edit', child: (_, __) => const EditProfileView()),
    ChildRoute('/orders', child: (_, __) => const MyOrdersView()),
    ChildRoute('/addresses', child: (_, __) => const SavedAddressesView()),
    ChildRoute('/address',
        child: (_, args) => EditAddressView(
            args: args.data is EditAddressArgs
                ? args.data as EditAddressArgs
                : null)),
    ChildRoute('/help', child: (_, __) => const HelpSupportView()),
    ChildRoute('/pin',
        child: (_, args) => PinLocationView(
            args: args.data is PinLocationArgs
                ? args.data as PinLocationArgs
                : null)),
  ];
}
