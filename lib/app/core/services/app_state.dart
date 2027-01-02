import 'package:flutter/foundation.dart';

import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/profile_models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';

/// Very small in-memory store for the starter.
/// Swap for Provider / Riverpod / Bloc + your API when you build the real app.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  String phone = '';
  final List<Order> orders = [];

  // Profile (SAMPLE until the profile API is connected).
  String name = Sample.name;
  String email = Sample.email;
  String? photoPath; // local file from camera / gallery

  /// GET /customer/profile (null until it answers; Profile tab shows 0s).
  CustomerProfile? profile;

  void applyProfile(CustomerProfile p) {
    profile = p.withStatsOf(profile);
    name = p.name;
    email = p.email;
    if (p.phone.isNotEmpty) phone = p.phone;
    notifyListeners();
  }

  /// Logout: the next user loads their own profile.
  void resetProfile() {
    profile = null;
    name = Sample.name;
    email = Sample.email;
    photoPath = null;
    notifyListeners();
  }

  /// Phone to show: the one used to log in, else the sample one.
  String get displayPhone => phone.isEmpty ? Sample.phone : phone;

  /// Delivered orders from before this session (SAMPLE).
  final List<Order> pastOrders = Sample.pastOrders();

  final List<Address> addresses = [...Sample.addresses];
  int _nextAddressNo = 3;

  Address? get defaultAddress {
    for (final a in addresses) {
      if (a.isDefault) return a;
    }
    return addresses.isEmpty ? null : addresses.first;
  }

  String newAddressId() => 'a${_nextAddressNo++}';

  /// Logged-in user from verify OTP (or the cache at splash).
  void applyUser(AuthUser user) {
    if (user.phone.isNotEmpty) phone = user.phone;
    name = user.name;
    email = user.email;
    notifyListeners();
  }

  void updateProfile(
      {required String name, required String email, String? photoPath}) {
    this.name = name;
    this.email = email;
    this.photoPath = photoPath;
    profile = profile?.copyWith(name: name, email: email);
    notifyListeners();
  }

  /// Adds [address], or replaces the saved one with the same id.
  /// A default [address] makes every other address non-default.
  void saveAddress(Address address) {
    final i = addresses.indexWhere((a) => a.id == address.id);
    final isFirst = addresses.isEmpty;
    final a = isFirst ? address.copyWith(isDefault: true) : address;
    if (a.isDefault) {
      for (var j = 0; j < addresses.length; j++) {
        if (addresses[j].isDefault && addresses[j].id != a.id) {
          addresses[j] = addresses[j].copyWith(isDefault: false);
        }
      }
    }
    i < 0 ? addresses.add(a) : addresses[i] = a;
    notifyListeners();
  }

  /// GET /customer/home answered: the sample addresses go, and the server's
  /// default address (if any) is saved as the default.
  void applyServerDefault(Address? address) {
    final sampleIds = {for (final a in Sample.addresses) a.id};
    addresses.removeWhere((a) => sampleIds.contains(a.id));
    if (address != null) {
      for (var i = 0; i < addresses.length; i++) {
        if (addresses[i].isDefault) {
          addresses[i] = addresses[i].copyWith(isDefault: false);
        }
      }
      final i = addresses.indexWhere((a) => a.id == address.id);
      final a = address.copyWith(isDefault: true);
      i < 0 ? addresses.insert(0, a) : addresses[i] = a;
    }
    notifyListeners();
  }

  /// GET /customer/addresses: the server's list replaces ours.
  /// One address stays the default (the first, if the server marks none).
  void replaceAddresses(List<Address> list) {
    addresses
      ..clear()
      ..addAll(list);
    if (addresses.isNotEmpty && !addresses.any((a) => a.isDefault)) {
      addresses[0] = addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  /// Logout: back to the sample addresses.
  void resetAddresses() {
    addresses
      ..clear()
      ..addAll(Sample.addresses);
    notifyListeners();
  }

  void removeAddress(Address address) {
    addresses.removeWhere((a) => a.id == address.id);
    // Keep one default address.
    if (address.isDefault && addresses.isNotEmpty) {
      addresses[0] = addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  int _nextOrderNo = 1042;

  String newOrderId() => 'DC${_nextOrderNo++}';

  void addOrder(Order order) {
    orders.insert(0, order);
    notifyListeners();
  }

  void update(Order order, OrderStatus status) {
    order.status = status;
    notifyListeners();
  }

  /// Swap [old] for [next] at the same place in the list (e.g. new shop).
  void replace(Order old, Order next) {
    final i = orders.indexOf(old);
    if (i < 0) {
      orders.insert(0, next);
    } else {
      orders[i] = next;
    }
    notifyListeners();
  }

  void remove(Order order) {
    orders.remove(order);
    notifyListeners();
  }

  void changed() => notifyListeners();
}
