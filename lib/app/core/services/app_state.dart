import 'package:flutter/foundation.dart';

import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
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
    notifyListeners();
  }

  /// Adds [address], or replaces the saved one with the same id.
  void saveAddress(Address address) {
    final i = addresses.indexWhere((a) => a.id == address.id);
    final isFirst = addresses.isEmpty;
    final a = isFirst ? address.copyWith(isDefault: true) : address;
    i < 0 ? addresses.add(a) : addresses[i] = a;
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
