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
import 'saved_addresses_viewmodel.dart';

/// Add or edit one saved address.
/// New address: POST /customer/addresses (LiveApi.addAddress).
/// Edit: PUT /customer/addresses/{id} (LiveApi.updateAddress), same body.
class EditAddressViewModel extends BaseViewModel {
  EditAddressViewModel(EditAddressArgs? args) : original = args?.address {
    final a = original;
    final p = args?.place;
    place = a != null
        ? Place(a.area, a.locality,
            lat: a.lat,
            lng: a.lng,
            area: a.area,
            city: a.city,
            state: a.state,
            pincode: a.pincode)
        : p ?? const Place('', Sample.currentLocation);
    type = a?.type ?? AddressType.home;
    flat = TextEditingController(text: a?.flat ?? '');
    building = TextEditingController(text: a?.building ?? '');
    landmark = TextEditingController(text: a?.landmark ?? '');
    contactName =
        TextEditingController(text: a?.contactName ?? AppState.instance.name);
    mobile = TextEditingController(
        text: _spaced(a?.mobile ?? AppState.instance.displayPhone));
  }

  late final ApiServices apiServices = Modular.get<ApiServices>();

  final Address? original;
  final formKey = GlobalKey<FormState>();

  /// Map pin: address line, lat / lng and area, city, state, pincode.
  late Place place;
  String get locality => place.line;
  late AddressType type;
  late final TextEditingController flat;
  late final TextEditingController building;
  late final TextEditingController landmark;
  late final TextEditingController contactName;
  late final TextEditingController mobile;

  bool get isNew => original == null;

  /// "Make this my default address". Always on (and locked) for the first
  /// address and for the one that is already the default: another address
  /// has to be made the default instead.
  late bool makeDefault = defaultLocked;
  bool get defaultLocked =>
      (original?.isDefault ?? false) || AppState.instance.addresses.isEmpty;

  void setMakeDefault(bool value) {
    if (defaultLocked) return;
    makeDefault = value;
    notifyListeners();
  }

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

  /// Add: POST /customer/addresses. Edit: PUT /customer/addresses/{id}.
  bool get isLive =>
      AppConfig.isLive(isNew ? LiveApi.addAddress : LiveApi.updateAddress);

  /// Validates and saves. Returns null when saved (page closed), else the
  /// message to show. A failed form shows its own field errors ('').
  Future<String?> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return '';
    final state = AppState.instance;
    var address = Address(
      id: original?.id ?? state.newAddressId(),
      type: type,
      flat: flat.text.trim(),
      building: building.text.trim(),
      landmark: landmark.text.trim(),
      locality: place.line,
      contactName: contactName.text.trim(),
      mobile: mobile.text.replaceAll(RegExp(r'\D'), ''),
      distanceKm: original?.distanceKm ?? 0.2, // SAMPLE
      // The first address is always the default one.
      isDefault: makeDefault || state.addresses.isEmpty,
      lat: place.lat,
      lng: place.lng,
      area: place.area,
      city: place.city,
      state: place.state,
      pincode: place.pincode,
    );
    if (isLive) {
      setBusy(true);
      final result = isNew
          ? await apiServices.addAddress(address)
          : await apiServices.updateAddress(address);
      setBusy(false);
      if (result.address == null) return result.error;
      address = result.address!;
    }
    state.saveAddress(address);
    Modular.to.pop();
    return null;
  }

  /// Opens the map; the chosen place comes back as the result.
  Future<void> changeOnMap() async {
    final picked = await Modular.to.pushNamed<Place>(AppRoutes.pinLocation,
        arguments:
            PinLocationArgs(line: place.line, lat: place.lat, lng: place.lng));
    if (picked == null) return;
    place = picked;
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
