import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'pin_location_viewmodel.dart';

/// Profile → Saved addresses. Rebuilds whenever AppState changes.
/// TODO: load / delete addresses with the API when AppConfig.useSampleData is false.
class SavedAddressesViewModel extends BaseViewModel {
  final _state = AppState.instance;

  List<Address> get addresses => _state.addresses;

  /// TODO: read the real location (add a location package).
  String get currentLocation => Sample.currentLocation;

  void init() => _state.addListener(notifyListeners);

  /// New address: place the pin first, then fill in the details.
  void addNew() => Modular.to.pushNamed(AppRoutes.pinLocation,
      arguments: const PinLocationArgs(forNewAddress: true));

  /// New address that starts from the current location.
  void useCurrentLocation() => Modular.to.pushNamed(AppRoutes.editAddress,
      arguments: EditAddressArgs(locality: currentLocation));

  void edit(Address a) => Modular.to
      .pushNamed(AppRoutes.editAddress, arguments: EditAddressArgs(address: a));

  Future<void> delete(BuildContext context, Address a) async {
    final result = await showOkCancelAlertDialog(
      context: context,
      title: 'Delete ${a.type.label} address?',
      message: a.fullText,
      okLabel: 'Delete',
      isDestructiveAction: true,
    );
    if (result == OkCancelResult.ok) _state.removeAddress(a);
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
  const EditAddressArgs({this.address, this.locality});
  final Address? address;
  final String? locality; // starting map location for a new address
}
