import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dryclean_pe_customer/app/core/common_functions/logout.dart'
    as common;
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/modules/home/home_shell_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Profile tab. User details come from PreferencesServices.appUserDetail
/// once the profile API is connected (ApiServices.getUserInfo).
/// Rebuilds whenever AppState changes (e.g. after Edit profile).
class ProfileViewModel extends BaseViewModel {
  PreferencesServices preferences = Modular.get<PreferencesServices>();
  final _state = AppState.instance;

  String get name => _state.name;
  String? get photoPath => _state.photoPath;
  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  String get phone {
    final p = _state.displayPhone;
    return p.length == 10 ? '${p.substring(0, 5)} ${p.substring(5)}' : p;
  }

  List<Order> get _allOrders => [..._state.orders, ..._state.pastOrders];

  int get ordersDone =>
      _allOrders.where((o) => o.status == OrderStatus.delivered).length;
  int get ratingsGiven => _allOrders.where((o) => o.shopRating != null).length;
  int get addressCount => _state.addresses.length;

  String get addressesText => switch (addressCount) {
        0 => 'Add an address',
        1 => '1 address saved',
        final n => '$n addresses saved',
      };

  void init() => _state.addListener(notifyListeners);

  // These pages are pushed on top of the tabs, so the bottom bar is hidden.
  void openEditProfile() => Modular.to.pushNamed(AppRoutes.editProfile);

  /// Switches to the Orders tab (bottom bar stays, Orders selected).
  void openMyOrders() => HomeTabs.open(HomeTabs.orders);
  void openAddresses() => Modular.to.pushNamed(AppRoutes.savedAddresses);
  void openHelp() => Modular.to.pushNamed(AppRoutes.help);

  Future<void> logout(BuildContext context) => common.logout(context);

  /// TODO: call the delete-account API before clearing the session.
  Future<void> deleteAccount(BuildContext context) async {
    final result = await showOkCancelAlertDialog(
      context: context,
      title: 'Delete your account?',
      message:
          'Your profile, saved addresses and order history will be removed. This cannot be undone.',
      okLabel: 'Delete',
      isDestructiveAction: true,
    );
    if (result != OkCancelResult.ok) return;
    await common.clearSession();
  }

  @override
  void dispose() {
    _state.removeListener(notifyListeners);
    super.dispose();
  }
}
