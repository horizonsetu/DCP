import 'package:dryclean_pe_customer/app/core/common_functions/logout.dart'
    as session;
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';

/// P6 · Partner profile: shop card, stats, availability, links.
class PartnerProfileViewModel extends BaseViewModel {
  final state = PartnerState.instance;

  void init() => state.addListener(notifyListeners);

  void setAvailable(bool v) => state.setAvailable(v);
  void openShopDetails() => Modular.to.pushNamed(AppRoutes.partnerShopDetails);
  void openHelp() => Modular.to.pushNamed(AppRoutes.help);
  Future<void> logout(BuildContext context) => session.logout(context);

  @override
  void dispose() {
    state.removeListener(notifyListeners);
    super.dispose();
  }
}
