import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'pin_location_viewmodel.dart';

/// Profile → Saved addresses. Rebuilds whenever AppState changes.
/// Live: the list comes from GET /customer/addresses each time the page opens.
/// Delete: DELETE /customer/addresses/{id} (edit: see EditAddressViewModel).
class SavedAddressesViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();
  final _state = AppState.instance;

  bool get isLive => AppConfig.isLive(LiveApi.addresses);

  List<Address> get addresses => _state.addresses;

  /// Under "Use my current location" (live: no sample place name).
  String get currentLocation =>
      isLive ? 'Set the pin at your GPS location' : Sample.currentLocation;

  /// The list failed to load and there is nothing to show.
  String? loadError;

  void init() {
    _state.addListener(notifyListeners);
    if (isLive) load();
  }

  Future<void> load({bool quiet = false}) async {
    final result = await apiServices.getAddresses(quiet: quiet);
    if (result.addresses != null) {
      loadError = null;
      _state.replaceAddresses(result.addresses!);
    } else {
      loadError = result.error;
      notifyListeners();
    }
  }

  /// Pull to refresh.
  Future<void> refresh() async {
    if (isLive) await load(quiet: true);
  }

  /// New address: place the pin first, then fill in the details.
  void addNew() => Modular.to.pushNamed(AppRoutes.pinLocation,
      arguments: const PinLocationArgs(forNewAddress: true));

  /// New address that starts from the current location: the map opens at
  /// the GPS position, so the pin's address parts are filled in.
  void useCurrentLocation() => addNew();

  void edit(Address a) => Modular.to
      .pushNamed(AppRoutes.editAddress, arguments: EditAddressArgs(address: a));

  /// "Set as default": PUT /customer/addresses/{id} with is_default true
  /// (same body as add / edit), then the server's list.
  Future<void> makeDefault(BuildContext context, Address a) async {
    final messenger = ScaffoldMessenger.of(context);
    final address = a.copyWith(isDefault: true);
    if (AppConfig.isLive(LiveApi.updateAddress)) {
      final result = await apiServices.updateAddress(address);
      if (result.address == null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result.error ?? '')));
        return;
      }
      _state.saveAddress(result.address!.copyWith(isDefault: true));
    } else {
      _state.saveAddress(address);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text('${a.type.label} is now your default address')));
    if (isLive) await load(quiet: true);
  }

  Future<void> delete(BuildContext context, Address a) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showOkCancelAlertDialog(
      context: context,
      title: 'Delete ${a.type.label} address?',
      message: a.fullText,
      okLabel: 'Delete',
      isDestructiveAction: true,
    );
    if (result != OkCancelResult.ok) return;
    if (AppConfig.isLive(LiveApi.deleteAddress)) {
      final result = await apiServices.deleteAddress(a.id);
      // The server's "message", e.g. "Address deleted".
      messenger
        ..hideCurrentSnackBar() // e.g. "Address saved" still showing
        ..showSnackBar(SnackBar(content: Text(result.message)));
      if (!result.ok) return;
      _state.removeAddress(a);
      // The server may pick a new default: take its list.
      if (isLive) await load(quiet: true);
    } else {
      _state.removeAddress(a);
    }
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    _state.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Arguments for AppRoutes.editAddress: an address to edit, or nothing to add one.
class EditAddressArgs {
  const EditAddressArgs({this.address, this.place});
  final Address? address;
  final Place? place; // chosen on the map for a new address
}
