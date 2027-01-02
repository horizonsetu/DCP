import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/model/home_models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/core/services/catalog_state.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import '../profile/pin_location_viewmodel.dart';

enum SpeedFilter {
  standard('Standard'),
  express('Express 2 days');

  final String label;
  const SpeedFilter(this.label);
}

/// Home "Filters" sheet. Null / empty = no limit.
class ShopFilters {
  const ShopFilters({
    this.maxKm,
    this.minRating,
    this.speed,
    this.clothTypes = const {},
  });
  final double? maxKm;
  final double? minRating;
  final SpeedFilter? speed;
  final Set<String> clothTypes; // ClothCategory names

  static const distanceOptions = [2.0, 5.0, 8.0];
  static const ratingOptions = [4.5, 4.0, 3.5];

  /// How many filter groups are on (badge on the Filters chip).
  int get activeCount =>
      (maxKm != null ? 1 : 0) +
      (minRating != null ? 1 : 0) +
      (speed != null ? 1 : 0) +
      (clothTypes.isNotEmpty ? 1 : 0);

  ShopFilters copyWith({
    double? Function()? maxKm,
    double? Function()? minRating,
    SpeedFilter? Function()? speed,
    Set<String>? clothTypes,
  }) =>
      ShopFilters(
        maxKm: maxKm != null ? maxKm() : this.maxKm,
        minRating: minRating != null ? minRating() : this.minRating,
        speed: speed != null ? speed() : this.speed,
        clothTypes: clothTypes ?? this.clothTypes,
      );

  bool matches(Shop s, List<ClothCategory> categories) {
    if (maxKm != null && s.distanceKm > maxKm!) return false;
    if (minRating != null && s.rating < minRating!) return false;
    if (speed == SpeedFilter.express && !s.hasExpress) return false;
    for (final name in clothTypes) {
      final c = categories.where((c) => c.name == name).firstOrNull;
      if (c != null && !s.menu.any((i) => c.itemIds.contains(i.id))) {
        return false;
      }
    }
    return true;
  }
}

class HomeViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();
  final _catalog = CatalogState.instance;

  bool get isLive => AppConfig.isLive(LiveApi.home);

  /// Home API failed and there is nothing to show yet.
  String? loadError;

  /// GET /customer/home (shops, cloth types, banners, default address).
  /// [quiet]: pull to refresh (no full-screen loader).
  Future<void> init() async {
    _catalog.addListener(notifyListeners);
    AppState.instance.addListener(notifyListeners);
    if (isLive) await load();
  }

  Future<void> load({bool quiet = false}) async {
    final result = await apiServices.getHome(quiet: quiet);
    if (result.data != null) {
      loadError = null;
      _catalog.apply(result.data!);
    } else if (!_catalog.fromServer) {
      loadError = result.error;
    }
    notifyListeners();
  }

  /// Pull to refresh. Returns a message when it failed.
  Future<String?> refresh() async {
    if (!isLive) return null;
    await load(quiet: true);
    return _catalog.fromServer ? null : loadError;
  }

  /// All shops near the user (sample until the home API answers).
  List<Shop> get allShops => _catalog.shops;

  /// Real data from the server (hides the SAMPLE tag).
  bool get fromServer => _catalog.fromServer;

  List<HomeBanner> get banners => _catalog.banners;

  /// Header: the default address (from "default_address" once the home API
  /// answers; follows the Saved addresses screen after that).
  Address? get _headerAddress =>
      _catalog.fromServer ? AppState.instance.defaultAddress : null;

  String get addressLabel =>
      _headerAddress?.type.label ??
      (_catalog.fromServer ? 'Add address' : AddressType.home.label);

  String get address {
    final a = _headerAddress;
    if (!_catalog.fromServer) return Sample.address;
    if (a == null) return 'Tap to add your pickup address';
    // The server's "full_text" while it is still the same address.
    final server = _catalog.defaultAddress;
    if (server != null && server.id == a.id && _catalog.addressLine != null) {
      return _catalog.addressLine!;
    }
    return a.fullText;
  }

  /// Header tap: Saved addresses, or straight to the map when there is none.
  void openAddresses() {
    if (_catalog.fromServer && _headerAddress == null) {
      Modular.to.pushNamed(AppRoutes.pinLocation,
          arguments: const PinLocationArgs(forNewAddress: true));
    } else {
      Modular.to.pushNamed(AppRoutes.savedAddresses);
    }
  }

  String get initial {
    final n = AppState.instance.name.trim();
    return n.isEmpty ? 'D' : n[0].toUpperCase();
  }

  /// Home shows the first few; "View all" opens the full list.
  static const homeCategoryCount = 5;
  List<ClothCategory> get categories =>
      _catalog.categories.take(homeCategoryCount).toList();
  bool get hasMoreCategories => _catalog.categories.length > homeCategoryCount;

  /// "What do you want cleaned?" item → shops for that category.
  void openCategory(ClothCategory category) =>
      Modular.to.pushNamed(AppRoutes.categoryShops, arguments: category);

  void viewAllCategories() => Modular.to.pushNamed(AppRoutes.allCategories);

  ShopFilters filters = const ShopFilters();

  /// Cloth types offered in the Filters sheet.
  List<ClothCategory> get clothTypes => _catalog.categories;

  void setFilters(ShopFilters value) {
    filters = value;
    notifyListeners();
  }

  void clearFilters() => setFilters(const ShopFilters());

  // Quick chips on Home.
  static const quickRating = 4.0;
  bool get ratingOn => filters.minRating == quickRating;
  void toggleRating() => setFilters(
      filters.copyWith(minRating: () => ratingOn ? null : quickRating));

  bool get expressOn => filters.speed == SpeedFilter.express;
  void toggleExpress() => setFilters(
      filters.copyWith(speed: () => expressOn ? null : SpeedFilter.express));

  /// Shops on the app that pass [f] (used for "Show N shops" while editing).
  int countFor(ShopFilters f) =>
      allShops.where((s) => s.onApp && f.matches(s, clothTypes)).length;

  /// The app ranks shops. Only shops on the app are listed.
  List<Shop> get shops {
    final list = allShops
        .where((s) => s.onApp && filters.matches(s, clothTypes))
        .toList();

    // The server already sends them ranked ("recommended").
    if (_catalog.fromServer) return list;

    // SAMPLE score: rating matters most, then distance.
    double score(Shop s) => s.rating * 2 - s.distanceKm * 0.5;
    return list..sort((a, b) => score(b).compareTo(score(a)));
  }

  void openShop(Shop shop) =>
      Modular.to.pushNamed(AppRoutes.shop, arguments: shop);

  @override
  void dispose() {
    _catalog.removeListener(notifyListeners);
    AppState.instance.removeListener(notifyListeners);
    super.dispose();
  }
}
