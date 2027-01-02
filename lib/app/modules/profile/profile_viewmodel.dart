import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dryclean_pe_customer/app/core/common_functions/logout.dart'
    as common;
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/profile_models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/modules/home/home_shell_viewmodel.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Profile tab. Live: everything comes from GET /customer/profile (no sample
/// data; empty text / 0 until it answers). Rebuilds whenever AppState changes
/// (e.g. after Edit profile).
class ProfileViewModel extends BaseViewModel {
  PreferencesServices preferences = Modular.get<PreferencesServices>();
  late ApiServices apiServices = Modular.get<ApiServices>();
  final _state = AppState.instance;

  bool get isLive => AppConfig.isLive(LiveApi.profile);
  CustomerProfile? get _profile => _state.profile;

  String get name => isLive ? (_profile?.name ?? '') : _state.name;
  String? get photoPath => _state.photoPath;
  String? get avatarUrl => isLive ? _profile?.avatar : null;
  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  String get phone {
    final p = isLive ? (_profile?.phone ?? '') : _state.displayPhone;
    return p.length == 10 ? '${p.substring(0, 5)} ${p.substring(5)}' : p;
  }

  List<Order> get _allOrders => [..._state.orders, ..._state.pastOrders];

  int get ordersDone => isLive
      ? (_profile?.ordersDone ?? 0)
      : _allOrders.where((o) => o.status == OrderStatus.delivered).length;
  int get ratingsGiven => isLive
      ? (_profile?.ratingsGiven ?? 0)
      : _allOrders.where((o) => o.shopRating != null).length;
  int get addressCount =>
      isLive ? (_profile?.savedAddresses ?? 0) : _state.addresses.length;

  String get addressesText => switch (addressCount) {
        0 => 'Add an address',
        1 => '1 address saved',
        final n => '$n addresses saved',
      };

  /// GET /customer/profile every time the Profile tab is opened or tapped
  /// (loader only while there is no profile yet).
  void init() {
    _state.addListener(notifyListeners);
    HomeTabs.opened.addListener(_tabOpened);
    _tabOpened(); // app started on the Profile tab
  }

  void _tabOpened() {
    if (isLive && HomeTabs.current.value == HomeTabs.profile) {
      load(quiet: _profile != null);
    }
  }

  bool _loading = false;

  Future<void> load({bool quiet = false}) async {
    if (_loading) return;
    _loading = true;
    final result = await apiServices.getProfile(quiet: quiet);
    _loading = false;
    if (result.profile != null) _state.applyProfile(result.profile!);
  }

  /// Pull to refresh.
  Future<void> refresh() async {
    if (isLive) await load(quiet: true);
  }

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
    HomeTabs.opened.removeListener(_tabOpened);
    super.dispose();
  }
}
