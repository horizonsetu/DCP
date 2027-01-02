import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/catalog_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Every "What do you want cleaned?" category, with the lowest price near you.
/// Cloth types from the home API (sample until it answers).
class AllCategoriesViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();

  final searchController = TextEditingController();
  String query = '';

  List<ClothCategory> get allCategories => CatalogState.instance.categories;

  /// Matches the category name or any item in it ("silk" → Sarees).
  List<ClothCategory> get categories {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allCategories;
    final itemNames = {
      for (final s in CatalogState.instance.shops)
        for (final i in s.menu) i.id: i.name.toLowerCase()
    };
    return allCategories.where((c) {
      if (c.name.toLowerCase().contains(q)) return true;
      return c.itemIds.any((id) => itemNames[id]?.contains(q) ?? false);
    }).toList();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void clearQuery() {
    searchController.clear();
    setQuery('');
  }

  /// Lowest price for this category across shops on the app (null: no shop has it).
  int? fromPrice(ClothCategory c) {
    int? min;
    for (final s in CatalogState.instance.shops.where((s) => s.onApp)) {
      for (final i in s.menu.where((i) => c.itemIds.contains(i.id))) {
        if (min == null || i.pricePerPiece < min) min = i.pricePerPiece;
      }
    }
    return min;
  }

  void openCategory(ClothCategory c) =>
      Modular.to.pushNamed(AppRoutes.categoryShops, arguments: c);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
