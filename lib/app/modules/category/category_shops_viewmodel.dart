import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Shops that clean one category (e.g. Sarees), opened from
/// "What do you want cleaned?" on Home.
class CategoryShopsViewModel extends BaseViewModel {
  CategoryShopsViewModel(this.category);

  ApiServices apiServices = Modular.get<ApiServices>();

  ClothCategory category;

  /// TODO: load from the API (shops by category) when AppConfig.useSampleData is false.
  List<Shop> allShops = Sample.shops;

  List<ClothCategory> get categories => Sample.categories;
  String get area => Sample.area;

  void selectCategory(ClothCategory value) {
    category = value;
    notifyListeners();
  }

  /// Lowest price in this shop for the selected category, or null if the
  /// shop does not clean it.
  int? fromPrice(Shop shop) {
    final prices = shop.menu
        .where((i) => category.itemIds.contains(i.id))
        .map((i) => i.pricePerPiece);
    if (prices.isEmpty) return null;
    return prices.reduce((a, b) => a < b ? a : b);
  }

  /// App shops that clean the category, sorted by "Recommended"
  /// (SAMPLE score: rating first, then distance — the backend should own this).
  List<Shop> get shops {
    double score(Shop s) => s.rating * 2 - s.distanceKm * 0.5;
    return allShops.where((s) => s.onApp && fromPrice(s) != null).toList()
      ..sort((a, b) => score(b).compareTo(score(a)));
  }

  void openShop(Shop shop) =>
      Modular.to.pushNamed(AppRoutes.shop, arguments: shop);

  void back() => Modular.to.pop();
}
