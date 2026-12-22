import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'saved_addresses_viewmodel.dart';

/// Arguments for AppRoutes.pinLocation.
class PinLocationArgs {
  const PinLocationArgs({this.line, this.forNewAddress = false});

  /// Address line to start from (null = current location).
  final String? line;

  /// true: Confirm opens Edit address for a new address.
  /// false: Confirm goes back and returns the chosen line (String).
  final bool forNewAddress;
}

/// Move the map to place the pin, or search for a place.
/// TODO: use a real map + places API and reverse geocoding. Until then the
/// pin moves through Sample.places as the map is dragged.
class PinLocationViewModel extends BaseViewModel {
  PinLocationViewModel(PinLocationArgs? args)
      : forNewAddress = args?.forNewAddress ?? false {
    final i = Sample.places.indexWhere((p) => p.line == args?.line);
    place = i >= 0
        ? Sample.places[i]
        : (args?.line == null
            ? Sample.places.first
            : Place(_nameOf(args!.line!), args.line!));
  }

  final bool forNewAddress;
  final searchController = TextEditingController();
  final searchFocus = FocusNode();

  late Place place;
  Offset mapOffset = Offset.zero;
  bool moving = false;
  double _dragged = 0;

  String get query => searchController.text.trim().toLowerCase();

  List<Place> get results => query.isEmpty
      ? const []
      : Sample.places
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.line.toLowerCase().contains(query))
          .toList();

  static String _nameOf(String line) {
    final parts = line.split(',');
    return (parts.length > 1 ? parts[1] : parts.first).trim();
  }

  void searchChanged(String _) => notifyListeners();

  void focusSearch() => searchFocus.requestFocus();

  void pick(Place p) {
    place = p;
    searchController.clear();
    searchFocus.unfocus();
    mapOffset = Offset.zero;
    notifyListeners();
  }

  void dragStart() {
    searchFocus.unfocus();
    moving = true;
    _dragged = 0;
    notifyListeners();
  }

  void drag(Offset delta) {
    mapOffset += delta;
    _dragged += delta.distance;
    notifyListeners();
  }

  /// SAMPLE: a long drag moves the pin to the next place.
  void dragEnd() {
    moving = false;
    if (_dragged > 60) {
      final i = Sample.places.indexOf(place);
      place = Sample.places[(i + 1) % Sample.places.length];
    }
    notifyListeners();
  }

  /// TODO: read the GPS location (add a location package).
  void useMyLocation() => pick(Sample.places.first);

  void confirm() {
    if (forNewAddress) {
      Modular.to.pushReplacementNamed(AppRoutes.editAddress,
          arguments: EditAddressArgs(locality: place.line));
    } else {
      Modular.to.pop(place.line);
    }
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    searchController.dispose();
    searchFocus.dispose();
    super.dispose();
  }
}
