/// Route names registered in AppModule and the feature modules (flutter_modular).
/// Use with `Modular.to.navigate(AppRoutes.home)` /
/// `Modular.to.pushNamed(AppRoutes.shop, arguments: shop)`.
class AppRoutes {
  static const String splash = '/';

  // signup module (/signup)
  static const String login = '/signup/';
  static const String otp = '/signup/otp';

  // home module (/home)
  static const String home = '/home/';

  // category module (/category)
  static const String categoryShops = '/category/'; // arguments: ClothCategory
  static const String allCategories = '/category/all';

  // shop module (/shop)
  static const String shop = '/shop/'; // arguments: Shop
  static const String checkout = '/shop/checkout'; // arguments: CheckoutArgs

  // orders module (/orders)
  static const String requestSent = '/orders/requestsent'; // arguments: Order
  static const String shopReplied = '/orders/shopreplied'; // arguments: Order
  static const String chooseShop = '/orders/chooseshop'; // arguments: Order
  static const String orderTracking = '/orders/tracking'; // arguments: Order
  static const String rateOrder = '/orders/rate'; // arguments: Order

  // profile module (/profile) — opened from the Profile tab, no bottom tabs
  static const String editProfile = '/profile/edit';
  static const String myOrders = '/profile/orders';
  static const String savedAddresses = '/profile/addresses';
  static const String editAddress =
      '/profile/address'; // arguments: EditAddressArgs?
  static const String help = '/profile/help';
  static const String pinLocation =
      '/profile/pin'; // arguments: PinLocationArgs?, returns String

  // partner module (/partner) — the Shop partner side of the app
  static const String partnerHome = '/partner/'; // arguments: int? tab
  static const String partnerRegister =
      '/partner/register'; // arguments: String? phone
  static const String partnerAvailability = '/partner/available';
  static const String partnerRequest = '/partner/request'; // PartnerOrder
  static const String partnerIntake = '/partner/intake'; // PartnerOrder
  static const String partnerCloth = '/partner/cloth'; // PartnerClothArgs
  static const String partnerShopDetails = '/partner/shop';

  /// Porter pickup for a Ready order: waiting / rider coming / no rider (PartnerOrder).
  static const String partnerPorter = '/partner/porter';
}
