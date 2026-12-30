import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/places_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stacked/stacked.dart';

import 'saved_addresses_viewmodel.dart';

/// Arguments for AppRoutes.pinLocation.
class PinLocationArgs {
  const PinLocationArgs({
    this.line,
    this.lat,
    this.lng,
    this.forNewAddress = false,
  });

  /// Address line to start from (shown until the map finds the address).
  final String? line;

  /// Map position to start from (null = current GPS location).
  final double? lat;
  final double? lng;

  /// true: Confirm opens Edit address for a new address.
  /// false: Confirm goes back and returns the chosen [Place].
  final bool forNewAddress;
}

/// A problem shown as a snackbar, with an optional "Settings" button.
class LocationNotice {
  const LocationNotice(this.message, [this.openSettings]);
  final String message;
  final Future<bool> Function()? openSettings;
}

/// Real Google Map with a fixed pin in the middle. When the map stops
/// moving, the address under the pin comes from the phone's own geocoder
/// (free, no Google Geocoding API). Search suggestions come from Places
/// Autocomplete ([PlacesService]); the chosen one is placed with the phone's
/// geocoder, as is a search sent from the keyboard.
class PinLocationViewModel extends BaseViewModel {
  PinLocationViewModel(PinLocationArgs? args)
      : forNewAddress = args?.forNewAddress ?? false,
        startedAtGps = args?.lat == null || args?.lng == null,
        target = LatLng(
          args?.lat ?? Sample.mapLat,
          args?.lng ?? Sample.mapLng,
        ) {
    final line = args?.line;
    if (line != null) {
      place = Place(_nameOf(line), line, lat: args?.lat, lng: args?.lng);
    }
  }

  static const double zoom = 17;

  final bool forNewAddress;

  /// No position given: move to the current location when the map opens.
  final bool startedAtGps;

  final searchController = TextEditingController();
  final searchFocus = FocusNode();

  /// Map position under the pin.
  LatLng target;
  late final CameraPosition initialCamera =
      CameraPosition(target: target, zoom: zoom);

  /// Address under the pin (null until the first lookup).
  Place? place;
  bool moving = false;
  bool findingAddress = false;
  bool searching = false;

  /// Live suggestions for the search box (Places Autocomplete).
  List<PlaceSuggestion> suggestions = const [];
  bool loadingSuggestions = false;
  Timer? _typing;
  int _suggestId = 0;

  /// Wait this long after the last letter before asking Google
  /// (fewer billed requests).
  static const typingPause = Duration(milliseconds: 450);

  /// Shows the blue "you are here" dot once location is allowed.
  bool locationAllowed = false;

  GoogleMapController? _map;
  int _lookupId = 0;
  bool _disposed = false;

  bool get canConfirm => !moving && !findingAddress && place != null;

  static String _nameOf(String line) {
    final parts = line.split(',');
    return (parts.length > 1 ? parts[1] : parts.first).trim();
  }

  // ---------------------------------------------------------------- map

  void onMapCreated(GoogleMapController controller) {
    _map = controller;
    if (startedAtGps) {
      useMyLocation(quiet: true);
    } else {
      _lookupAddress();
    }
  }

  void cameraMoveStarted() {
    searchFocus.unfocus();
    moving = true;
    notifyListeners();
  }

  void cameraMove(CameraPosition position) => target = position.target;

  void cameraIdle() {
    if (!moving) return;
    moving = false;
    _lookupAddress();
  }

  Future<void> _moveTo(LatLng to) async {
    target = to;
    final map = _map;
    if (map == null) return;
    // Camera idle runs the address lookup when the animation ends.
    await map.animateCamera(CameraUpdate.newLatLngZoom(to, zoom));
    // Already there (no camera move): still show the address.
    if (!_disposed && !moving && place == null) _lookupAddress();
  }

  // ------------------------------------------------------------- address

  Future<void> _lookupAddress() async {
    final id = ++_lookupId;
    final at = target;
    findingAddress = true;
    notifyListeners();

    Place? found;
    try {
      final marks = await placemarkFromCoordinates(at.latitude, at.longitude);
      if (marks.isNotEmpty) found = placeFrom(marks.first, at);
    } catch (_) {
      // No internet / no geocoder on the phone: keep the coordinates.
    }
    if (_disposed || id != _lookupId) return; // a newer lookup started

    place = found ??
        Place('Pinned location',
            '${at.latitude.toStringAsFixed(5)}, ${at.longitude.toStringAsFixed(5)}',
            lat: at.latitude, lng: at.longitude);
    findingAddress = false;
    notifyListeners();
  }

  static final _plusCode = RegExp(r'^[23456789CFGHJMPQRVWX]{4,8}\+');

  /// Phone geocoder result -> Place, e.g.
  /// "Okhla Vihar" / "B-12, Main Road, Okhla Vihar, Jamia Nagar, New Delhi 110025".
  @visibleForTesting
  static Place placeFrom(Placemark m, LatLng at) {
    String clean(String? s) {
      final t = (s ?? '').trim();
      return _plusCode.hasMatch(t) ? '' : t; // skip "H7J2+3R" style codes
    }

    final city = [clean(m.locality), clean(m.postalCode)]
        .where((s) => s.isNotEmpty)
        .join(' ');
    final parts = <String>[];
    for (final p in [
      clean(m.name),
      clean(m.street),
      clean(m.subLocality),
      clean(m.subAdministrativeArea),
      city,
    ]) {
      final lower = p.toLowerCase();
      if (p.isEmpty) continue;
      // Skip parts already inside another part ("Okhla" vs "Okhla Vihar").
      if (parts.any((q) => q.toLowerCase().contains(lower))) continue;
      parts.removeWhere((q) => lower.contains(q.toLowerCase()));
      parts.add(p);
    }
    final name = [m.subLocality, m.locality, m.street, m.name]
        .map(clean)
        .firstWhere((s) => s.isNotEmpty, orElse: () => 'Pinned location');
    final area = [m.subLocality, m.locality, m.street]
        .map(clean)
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    return Place(name, parts.isEmpty ? name : parts.join(', '),
        lat: at.latitude,
        lng: at.longitude,
        area: area,
        city: [m.locality, m.subAdministrativeArea]
            .map(clean)
            .firstWhere((s) => s.isNotEmpty, orElse: () => ''),
        state: clean(m.administrativeArea),
        pincode: clean(m.postalCode));
  }

  // ------------------------------------------------------------ location

  /// Moves the map to the GPS location. Returns a notice to show when
  /// location is off or not allowed ([quiet]: on open, only ask once).
  Future<LocationNotice?> useMyLocation({bool quiet = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (quiet) return _lookupStart();
        return const LocationNotice('Turn on location to find your address',
            Geolocator.openLocationSettings);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (quiet) return _lookupStart();
        return permission == LocationPermission.deniedForever
            ? const LocationNotice(
                'Allow location for DryClean Pe in Settings, or move the map',
                Geolocator.openAppSettings)
            : const LocationNotice(
                'Location not allowed. Move the map to place the pin');
      }
      if (!locationAllowed && !_disposed) {
        locationAllowed = true;
        notifyListeners();
      }

      Position? pos = await Geolocator.getLastKnownPosition();
      // Show the last known spot at once, then the exact one.
      if (pos != null) await _moveTo(LatLng(pos.latitude, pos.longitude));
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 10)),
        );
      } on TimeoutException {
        // Keep the last known position.
      }
      if (_disposed) return null;
      if (pos == null) {
        if (quiet) return _lookupStart();
        return const LocationNotice(
            'Could not find your location. Move the map to place the pin');
      }
      await _moveTo(LatLng(pos.latitude, pos.longitude));
      return null;
    } catch (_) {
      if (quiet) return _lookupStart();
      return const LocationNotice(
          'Could not find your location. Move the map to place the pin');
    }
  }

  /// GPS not used on open: show the address of the starting point.
  LocationNotice? _lookupStart() {
    if (!_disposed && place == null) _lookupAddress();
    return null;
  }

  // -------------------------------------------------------------- search

  void focusSearch() => searchFocus.requestFocus();

  void searchChanged(String text) {
    _typing?.cancel();
    final q = text.trim();
    if (q.length < 3) {
      _suggestId++; // drop answers still on the way
      suggestions = const [];
      loadingSuggestions = false;
      notifyListeners();
      return;
    }
    loadingSuggestions = true;
    notifyListeners();
    _typing = Timer(typingPause, () => _loadSuggestions(q));
  }

  Future<void> _loadSuggestions(String q) async {
    final id = ++_suggestId;
    final found = await PlacesService.instance
        .autocomplete(q, lat: target.latitude, lng: target.longitude);
    if (_disposed || id != _suggestId) return; // newer letters typed
    suggestions = found;
    loadingSuggestions = false;
    notifyListeners();
  }

  void _clearSearch() {
    _typing?.cancel();
    _suggestId++;
    suggestions = const [];
    loadingSuggestions = false;
    searchController.clear();
    searchFocus.unfocus();
  }

  /// A suggestion was tapped: move the map there.
  Future<String?> pickSuggestion(PlaceSuggestion s) async {
    PlacesService.instance.endSession();
    _clearSearch();
    searching = true;
    notifyListeners();
    final at = await _locate(s.full);
    if (_disposed) return null;
    searching = false;
    notifyListeners();
    if (at == null) {
      return 'Could not open "${s.main}" on the map. Move the map to it';
    }
    await _moveTo(at);
    return null;
  }

  /// Phone geocoder (free): text -> map position.
  static Future<LatLng?> _locate(String text) async {
    try {
      final found = await locationFromAddress(
          text.toLowerCase().contains('india') ? text : '$text, India');
      if (found.isEmpty) return null;
      return LatLng(found.first.latitude, found.first.longitude);
    } catch (_) {
      return null; // NoResultFoundException or no internet
    }
  }

  /// Finds the typed place with the phone's geocoder and moves the map.
  /// Returns a message when nothing was found.
  Future<String?> search(String text) async {
    final q = text.trim();
    if (q.isEmpty) return null;
    // Keyboard search picks the first suggestion when there is one.
    if (suggestions.isNotEmpty) return pickSuggestion(suggestions.first);
    _typing?.cancel();
    _suggestId++;
    loadingSuggestions = false;
    searching = true;
    notifyListeners();
    final at = await _locate(q);
    if (_disposed) return null;
    searching = false;
    notifyListeners();
    if (at == null) return 'No place found for "$q". Try another name';
    PlacesService.instance.endSession();
    _clearSearch();
    await _moveTo(at);
    return null;
  }

  // ------------------------------------------------------------- confirm

  void confirm() {
    final p = place;
    if (p == null) return;
    if (forNewAddress) {
      Modular.to.pushReplacementNamed(AppRoutes.editAddress,
          arguments: EditAddressArgs(place: p));
    } else {
      Modular.to.pop(p);
    }
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    _disposed = true;
    _typing?.cancel();
    PlacesService.instance.endSession();
    _map?.dispose();
    searchController.dispose();
    searchFocus.dispose();
    super.dispose();
  }
}
