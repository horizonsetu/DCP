import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'checkout_viewmodel.dart';

/// Shop details + price list. Customer adds items (one shop per order).
class ShopViewModel extends BaseViewModel {
  ShopViewModel(this.shop);

  ApiServices apiServices = Modular.get<ApiServices>();

  final Shop shop;
  final Map<ClothItem, int> cart = {};

  /// Answers from the "add cloth" sheet, one entry per piece in the cart.
  final Map<ClothItem, List<ClothDetails>> details = {};

  int get count => cart.values.fold(0, (a, b) => a + b);
  int get total =>
      cart.entries.fold(0, (sum, e) => sum + e.key.pricePerPiece * e.value);

  List<String> get categories =>
      shop.menu.map((e) => e.category).toSet().toList();

  /// One more piece, described on the "add cloth" sheet.
  void addPiece(ClothItem item, ClothDetails answers) {
    (details[item] ??= []).add(answers);
    cart[item] = (cart[item] ?? 0) + 1;
    notifyListeners();
  }

  /// One piece less (drops the last one added).
  void removePiece(ClothItem item) {
    removeLastPiece(cart, details, item);
    notifyListeners();
  }

  Future<void> goToCheckout() async {
    await Modular.to.pushNamed(AppRoutes.checkout,
        arguments: CheckoutArgs(shop: shop, cart: cart, details: details));
    notifyListeners(); // cart may have changed on the checkout screen
  }
}
