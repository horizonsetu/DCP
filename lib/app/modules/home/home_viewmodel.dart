import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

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

  /// All shops near the user. Sample data for now;
  /// TODO: load from the API (apiServices.getShops) when AppConfig.useSampleData is false.
  List<Shop> allShops = Sample.shops;

  String get address => Sample.address;

  /// Home shows the first few; "View all" opens the full list.
  static const homeCategoryCount = 5;
  List<ClothCategory> get categories =>
      Sample.categories.take(homeCategoryCount).toList();
  bool get hasMoreCategories => Sample.categories.length > homeCategoryCount;

  /// "What do you want cleaned?" item → shops for that category.
  void openCategory(ClothCategory category) =>
      Modular.to.pushNamed(AppRoutes.categoryShops, arguments: category);

  void viewAllCategories() => Modular.to.pushNamed(AppRoutes.allCategories);

  ShopFilters filters = const ShopFilters();

  /// Cloth types offered in the Filters sheet.
  List<ClothCategory> get clothTypes => Sample.categories;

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

    // SAMPLE score: rating matters most, then distance. Your backend should own this.
    double score(Shop s) => s.rating * 2 - s.distanceKm * 0.5;
    return list..sort((a, b) => score(b).compareTo(score(a)));
  }

  void openShop(Shop shop) =>
      Modular.to.pushNamed(AppRoutes.shop, arguments: shop);
}
