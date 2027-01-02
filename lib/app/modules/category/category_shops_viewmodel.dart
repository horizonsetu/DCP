import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/catalog_state.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Shops that clean one category (e.g. Sarees), opened from
/// "What do you want cleaned?" on Home.
class CategoryShopsViewModel extends BaseViewModel {
  CategoryShopsViewModel(this.category);

  ApiServices apiServices = Modular.get<ApiServices>();

  ClothCategory category;

  /// Shops and cloth types from the home API (sample until it answers).
  List<Shop> get allShops => CatalogState.instance.shops;

  List<ClothCategory> get categories => CatalogState.instance.categories;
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
    final list =
        allShops.where((s) => s.onApp && fromPrice(s) != null).toList();
    // The server already sends them ranked ("recommended").
    if (CatalogState.instance.fromServer) return list;
    double score(Shop s) => s.rating * 2 - s.distanceKm * 0.5;
    return list..sort((a, b) => score(b).compareTo(score(a)));
  }

  void openShop(Shop shop) =>
      Modular.to.pushNamed(AppRoutes.shop, arguments: shop);

  void back() => Modular.to.pop();
}
