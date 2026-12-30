# DryClean Pe – Customer app (Flutter starter)

A small, clean starting point for the DryClean Pe **customer** app.
It follows the agreed product decisions and uses the brand assets (navy / saffron / green, Poppins).

**Everything shown is SAMPLE data** (shop names, prices, ratings, express fee, reply time, OTPs).
Pricing and payment rules are still to be agreed with the team.

## Run it

The project uses **FVM with Flutter 3.24.0** (same as sp-flutter-new, see `.fvmrc`).

```bash
fvm flutter pub get
fvm flutter run        # Android / iOS device or emulator
fvm flutter test       # flow test: splash → login → OTP → home → shop → checkout → order → rate
```

Login works with any 10-digit number, and the OTP screen accepts any 6 digits.
There are **no flavors**: one `lib/main.dart`, one Android/iOS target, no `--flavor` argument.

## Architecture (same setup as sp-flutter-new)

| sp-flutter-new | DCP |
|---|---|
| `lib/flavors.dart` (`F.baseUrl`, `F.title`, colours) | `lib/app_config.dart` (`AppConfig.*`, one value each, no `Flavor` enum) |
| `lib/main_<flavor>.dart` | `lib/main.dart` (Hive init, `runZonedGuarded`, prints silenced in release) |
| `lib/app/app_module.dart` / `app_widget.dart` | same: flutter_modular routes + DI binds, `MaterialApp.router` |
| `lib/app/core/services/api_services.dart` | same pattern: Dio + `apiConfig()` interceptors |
| `secure_storage_services`, `encryption_service`, `hive_service`, `preferences_services` | same (trimmed to what DCP needs) |
| `UIHelper.showApiErrorDialog` / `showOkAlertDialogHelper`, `Loader` | same rules (only 5xx shows a dialog, network errors are silent, one "check internet" popup) |
| `core/constants/*`, `core/utils/globals.dart` | same files, DCP keys |
| stacked `BaseViewModel` + `ViewModelBuilder` | same package, use it for new screens |

```
lib/
  main.dart                          start-up
  app_config.dart                    base URL, API path, app name, colours, useSampleData
  app/
    app_module.dart                  DI binds + ModuleRoutes
    app_widget.dart                  MaterialApp.router
    components/                      shared widgets (cards, qty stepper, bottom bar, order summary)
    core/
      constants/                     app_constants, app_routes, cache/hive/secure-storage keys
      model/                         models.dart, sample_data.dart
      services/                      api_services, app_state, secure_storage, encryption, hive, preferences
      helpers/                       ui_helpers, flutter_overlay_loader, app_utils
      theme/app_theme.dart
      common_functions/logout.dart
      utils/globals.dart
    modules/
      splash/    splash_module, splash_page                  /            token → /home/ or /signup/
      signup/    signup_module, login_*, otp_*               /signup/     /signup/otp
      home/      home_module, home_shell_*, home_*           /home/       (tabs: Home · Orders · Profile)
      shop/      shop_module, shop_*, checkout_*             /shop/       /shop/checkout
      orders/    orders_module, orders_*, request_sent_*,    /orders/requestsent  /orders/shopreplied
                 shop_replied_*, order_tracking_*, rate_order_*   /orders/tracking  /orders/rate
      profile/   profile_view, profile_viewmodel             (tab inside home)
```

Every screen is a `*_view.dart` (UI, `ViewModelBuilder`) plus a `*_viewmodel.dart`
(`BaseViewModel`: state, `ApiServices` calls, navigation with `Modular.to`).
All route names are in `lib/app/core/constants/app_routes.dart`.

`AppConfig.useSampleData = true` keeps the starter working without a server.
Set it to `false` and the view models call `ApiServices` (login / OTP are wired; shops, orders and
rating have `TODO` markers where the API call goes).

### Network rules (`ApiServices.apiConfig()`)

- Base URL: `AppConfig.baseUrl + AppConfig.apiPath` (`endPoint`). Change the environment in `app_config.dart`.
- Header `Token: <token>` from secure storage on every call. Login calls skip it with
  `Options(extra: {'endpoint': 'access_token'})`.
- Offline → request rejected + one "Please check internet connection." popup.
- String bodies are JSON-decoded. Body `statusCode` must be `"200"`.
- Body `statusCode` 1007 / 1008 / 1009 or HTTP 401 → token cleared, navigate to `/login/`.
- Every API method follows the same shape:

```dart
Future<dynamic> getSomething(dynamic postParams) async {
  try {
    await apiConfig();
    var respons = await client.post('$endPoint/something', data: postParams);
    return respons.data;
  } on DioException catch (e) {
    UIHelper.showApiErrorDialog(m_context, e);
    return {};
  }
}
```

### A new screen / module (stacked + modular)

```dart
class OrdersViewModel extends BaseViewModel {
  ApiServices apiServices = Modular.get<ApiServices>();
  List<dynamic> itemList = [];

  Future getOrders() async {
    setBusy(true);
    final response = await apiServices.getOrders({'action': 'list'});
    if (response['statusCode'] == '200') itemList = List.from(response['response']);
    setBusy(false);
  }
}

// in the view
ViewModelBuilder<OrdersViewModel>.reactive(
  viewModelBuilder: () => OrdersViewModel(),
  onViewModelReady: (model) => model.getOrders(),
  builder: (context, model, child) => model.isBusy ? const Loading() : ...,
);
```

New feature = new folder `lib/app/modules/<feature>/` with `<feature>_module.dart`,
`*_view.dart` and `*_viewmodel.dart`. Register it in `AppModule.routes`
(`ModuleRoute('/<feature>', module: <Feature>Module())`), add its paths to `AppRoutes`, and navigate with
`Modular.to.pushNamed(AppRoutes.x, arguments: ...)` / `Modular.to.navigate(AppRoutes.home)`.
Read arguments in the module: `ChildRoute('/', child: (_, args) => MyView(item: args.data as Item))`.

### Still to set

- `AppConfig.baseUrl`, `apiPath`, `supportEmail`, and the endpoint paths in `api_services.dart`
  (`sendLoginOtp`, `verifyLoginOtp`, `getUserInfo` are placeholders).
- Firebase (Crashlytics / push) is not added yet: `_logApiFailure` in `api_services.dart` and
  the zone error handler in `main.dart` are the hooks.
- Android release key: add `storeFile`, `storePassword`, `keyAlias`, `keyPassword` to
  `android/local.properties` (until then release builds use the debug key).

## Google Maps

The "Set your pickup point" screen (Profile → Saved addresses → Add new /
Change on map) uses a real Google Map with a fixed pin in the middle.

- **Map:** `google_maps_flutter`. Free on Android and iOS (no usage limit).
- **Address under the pin:** `geocoding`, the phone's own geocoder. Free,
  no Google Geocoding API and no key.
- **Search suggestions while typing:** Places API (New) Autocomplete
  (`PlacesService`). Paid after the free monthly allowance: enable
  "Places API (New)", tick it in both keys' API restrictions, and set a
  daily quota (about 300 requests) under Places API (New) → Quotas. The key
  is read from the manifest / Info.plist through the `drycleanpe/maps`
  channel and sent with the app's package + SHA-1 (Android) or bundle id
  (iOS). When the quota runs out the list stays empty; keyboard search
  (phone geocoder) still works.
- **Current location:** `geolocator` (asks for permission; if refused, the
  user moves the map by hand).
- The chosen `lat` / `lng` are kept on `Address`; send them to the save
  address API.

Keys (Google Cloud → Credentials, one project with billing on):

| Platform | Enable | Restrict key to | Put the key in |
|---|---|---|---|
| Android | Maps SDK for Android | Android apps: `com.drycleanpe.app` + debug and release SHA-1 | `android/local.properties`: `mapsApiKey=AIza...` (not committed) |
| iOS | Maps SDK for iOS | iOS apps: `com.drycleanpe.app` | `ios/Runner/Info.plist`: `GMSApiKey` |

Until the keys are added the map shows grey with the Google logo; the rest
of the screen still works.

Flutter 3.24 pins: `geolocator` 13.x and `geolocator_android` 4.6.1 (newer
versions need Flutter 3.27+).

## Screens and flow

```
Login (Customer / Shop partner) → OTP → Home
Home → Shop → add items → Checkout (pickup slot, Standard / Express, bill, Pay now / Pay at delivery)
     → Request sent (shop has 15 min, sample) → Shop accepts / offers new date / declines
     → Order tracking (pickup OTP → at shop → cleaning → out for delivery → delivered)
     → Rate shop + pickup/delivery, report damage within 48 h
Bottom tabs: Home · Orders · Profile
```

| Folder | What it is |
|---|---|
| `lib/app/core/theme/app_theme.dart` | `AppColors` (brand colours) and `ThemeData` with Poppins |
| `lib/app/core/model/models.dart` | `Shop`, `ClothItem`, `Order`, `OrderStatus`, `PaymentMode` … |
| `lib/app/core/model/sample_data.dart` | **All sample data** in one place (shops, prices, express fee, reply window) |
| `lib/app/core/services/app_state.dart` | In-memory store for orders (replace with API data) |
| `lib/app/components/` | Shared pieces: cards, `SampleTag`, qty stepper, bottom action bar, cloth icons |
| `modules/signup/` | Role switch + mobile number, 6-digit OTP with resend timer |
| `modules/home/` | Bottom navigation; address, search, banner, categories, sort, shop list (shops on the app only) |
| `modules/shop/` | Shop details + price list; checkout: items, pickup day + time, delivery speed, bill upfront, payment |
| `modules/orders/` | Orders list; request sent countdown; shop offers new date; tracking timeline + OTPs; rating + report damage |
| `modules/profile/` | Profile, help contact, log out |

## Agreed rules built in

- One app, two roles at login. Only the Customer side is built here (Shop partner shows a "not in this starter" message).
- One shop per order. Dry cleaning only.
- Customer picks the **pickup** day and time ("Now" or a slot). Customer does **not** pick delivery time:
  we show "Expected delivery in 4–5 days", or Express in 2 days at extra cost.
- Pickup & delivery by Porter, free for the customer.
- Bill (items × price per piece) shown before sending the request.
- Pay now (online) or Pay at delivery (cash or online to the Porter).
- Shop can Accept, Decline or Offer a new date. Customer can accept or choose another shop.

## "Demo" buttons

The request and tracking screens have small **Demo** buttons that stand in for the shop's reply and
for Porter / shop status updates. In the real app these come from your backend (API + push notifications).
Search the code for `DEMO` and `TODO` to find them.

## Next steps (suggested)

1. Move screens to stacked view models (see "A new screen" above) and replace `AppState`.
2. Connect the API through `ApiServices`: OTP login, shops list, prices, orders, order status updates.
3. Add deep links / push when needed (Firebase, as in sp-flutter-new).
4. Add a payment SDK for "Pay now".
5. App icon and splash: uncomment `flutter_launcher_icons` and `flutter_native_splash` in
   `pubspec.yaml`, then run `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.

## Assets

`assets/` is the DryClean Pe customer asset pack (logos, icons, cloth icons, illustrations, Poppins).
See `docs/ASSETS.md` for sizes and how to use them (PNG and SVG). SVGs are kept for later use with `flutter_svg`.

## Note on Flutter 3.47+

Checked with Flutter 3.50.3. From Flutter 3.47 the analyzer shows an *info* that
`package:flutter/material.dart` is deprecated in favour of the new `material_ui` package.
It is only a hint: the app builds and runs. The starter keeps `material.dart` so it also works
on older Flutter versions. Switch the imports when your team is on 3.47 or newer.
