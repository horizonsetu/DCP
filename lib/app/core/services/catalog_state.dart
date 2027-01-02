import 'package:flutter/foundation.dart';

import 'package:dryclean_pe_customer/app/core/model/home_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';

/// Shops, cloth types and banners for the customer screens (Home, View all
/// categories, category shops, choose another shop). Sample data until
/// GET /customer/home answers; then [apply] replaces it.
class CatalogState extends ChangeNotifier {
  CatalogState._();
  static final CatalogState instance = CatalogState._();

  List<Shop> shops = Sample.shops;
  List<ClothCategory> categories = Sample.categories;
  List<HomeBanner> banners = const [];

  /// Home header: the server's default address (null = sample).
  Address? defaultAddress;
  String? addressLine;

  /// True once the home API has answered (data is real, not sample).
  bool fromServer = false;

  void apply(HomeData data) {
    shops = data.shops;
    categories = data.categories;
    banners = data.banners;
    defaultAddress = data.defaultAddress;
    addressLine = data.addressLine.isEmpty ? null : data.addressLine;
    fromServer = true;
    AppState.instance.applyServerDefault(data.defaultAddress);
    notifyListeners();
  }

  /// Logout: back to sample data.
  void reset() {
    shops = Sample.shops;
    categories = Sample.categories;
    banners = const [];
    defaultAddress = null;
    addressLine = null;
    fromServer = false;
    AppState.instance.resetAddresses();
    notifyListeners();
  }
}
