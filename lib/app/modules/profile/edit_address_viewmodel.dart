import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'pin_location_viewmodel.dart';
import 'saved_addresses_viewmodel.dart';

/// Add or edit one saved address.
/// TODO: save with the API when AppConfig.useSampleData is false.
class EditAddressViewModel extends BaseViewModel {
  EditAddressViewModel(EditAddressArgs? args)
      : original = args?.address,
        locality = args?.address?.locality ??
            args?.locality ??
            Sample.currentLocation {
    final a = original;
    type = a?.type ?? AddressType.home;
    flat = TextEditingController(text: a?.flat ?? '');
    building = TextEditingController(text: a?.building ?? '');
    landmark = TextEditingController(text: a?.landmark ?? '');
    contactName =
        TextEditingController(text: a?.contactName ?? AppState.instance.name);
    mobile = TextEditingController(
        text: _spaced(a?.mobile ?? AppState.instance.displayPhone));
  }

  final Address? original;
  final formKey = GlobalKey<FormState>();
  String locality;
  late AddressType type;
  late final TextEditingController flat;
  late final TextEditingController building;
  late final TextEditingController landmark;
  late final TextEditingController contactName;
  late final TextEditingController mobile;

  bool get isNew => original == null;

  static String _spaced(String m) =>
      m.length == 10 ? '${m.substring(0, 5)} ${m.substring(5)}' : m;

  void setType(AddressType t) {
    type = t;
    notifyListeners();
  }

  static String? required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Needed' : null;

  static String? validateMobile(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ? null : 'Enter 10 digits';
  }

  bool save() {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    AppState.instance.saveAddress(Address(
      id: original?.id ?? AppState.instance.newAddressId(),
      type: type,
      flat: flat.text.trim(),
      building: building.text.trim(),
      landmark: landmark.text.trim(),
      locality: locality,
      contactName: contactName.text.trim(),
      mobile: mobile.text.replaceAll(RegExp(r'\D'), ''),
      distanceKm: original?.distanceKm ?? 0.2, // SAMPLE
      isDefault: original?.isDefault ?? false,
    ));
    Modular.to.pop();
    return true;
  }

  /// Opens the map; the chosen address line comes back as the result.
  Future<void> changeOnMap() async {
    final line = await Modular.to.pushNamed<String>(AppRoutes.pinLocation,
        arguments: PinLocationArgs(line: locality));
    if (line == null) return;
    locality = line;
    notifyListeners();
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    for (final c in [flat, building, landmark, contactName, mobile]) {
      c.dispose();
    }
    super.dispose();
  }
}
