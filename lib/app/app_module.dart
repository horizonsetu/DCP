import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:dryclean_pe_customer/app/modules/category/category_module.dart';
import 'package:dryclean_pe_customer/app/modules/home/home_module.dart';
import 'package:dryclean_pe_customer/app/modules/orders/orders_module.dart';
import 'package:dryclean_pe_customer/app/modules/partner/partner_module.dart';
import 'package:dryclean_pe_customer/app/modules/profile/profile_module.dart';
import 'package:dryclean_pe_customer/app/modules/shop/shop_module.dart';
import 'package:dryclean_pe_customer/app/modules/signup/signup_module.dart';
import 'package:dryclean_pe_customer/app/modules/splash/splash_module.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// Root module: global services (DI) + top-level routes.
/// Access services anywhere with `Modular.get<ApiServices>()`.
class AppModule extends Module {
  @override
  List<Bind> get binds => [
        Bind.singleton((i) => ApiServices()),
        Bind.singleton((i) => PreferencesServices()),
        Bind.singleton((i) => SecureStorageServices()),
      ];

  @override
  List<ModularRoute> get routes => [
        ModuleRoute(Modular.initialRoute, module: SplashModule()),
        ModuleRoute('/signup', module: SignupModule()),
        ModuleRoute('/home', module: HomeModule()),
        ModuleRoute('/category', module: CategoryModule()),
        ModuleRoute('/shop', module: ShopModule()),
        ModuleRoute('/orders', module: OrdersModule()),
        ModuleRoute('/profile', module: ProfileModule()),
        ModuleRoute('/partner', module: PartnerModule()),
        // New feature: create lib/app/modules/<feature>/<feature>_module.dart
        // and add ModuleRoute('/<feature>', module: <Feature>Module()) here.
      ];
}
