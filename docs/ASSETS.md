# DryClean Pe – Customer app assets for Flutter

Everything here is our own artwork, drawn in the DryClean Pe style (navy, saffron, green, Poppins).
No third-party icons or photos are used, so there is no licence to credit. Poppins is under the SIL Open Font Licence (see `assets/fonts/OFL.txt`).

## How to use

1. Copy the `assets/` folder into the root of your Flutter project (next to `pubspec.yaml`).
2. Add the entries below to `pubspec.yaml`.
3. Run `flutter pub get`.

## Folder layout

```
assets/
  images/          logo_mark, logo_full, logo_full_white, splash_logo
  icons/           24 dp line icons (hanger, free_pickup, bill_upfront, otp_lock, verified, express,
                   porter_bike, location_pin, star, star_outline, stain, camera_add, clock_slot,
                   calendar, refund, report_issue, home, orders, profile, filter)
  icons/clothes/   48 dp cloth-type icons (shirt, suit, saree, lehenga, jacket, trousers, kurta,
                   blanket, curtains, shoes)
  illustrations/   login_hero, otp_phone, shop_storefront, empty_no_shops, empty_no_orders,
                   waiting_for_shop, porter_on_the_way, success_delivered
  app_icon/        1024 px app icon files for flutter_launcher_icons (not loaded by the app)
  fonts/           Poppins Regular / Medium / SemiBold / Bold
```

Each of `images/`, `icons/`, `icons/clothes/` and `illustrations/` has:
- `name.png` = 1x, `2.0x/name.png` = 2x, `3.0x/name.png` = 3x (Flutter picks the right one by itself)
- `svg/name.svg` = the same artwork as SVG

## pubspec.yaml

```yaml
dependencies:
  flutter_svg: ^2.0.10        # only if you use the SVGs
  google_fonts: ^6.2.1        # optional: or use the bundled Poppins below

dev_dependencies:
  flutter_launcher_icons: ^0.14.1
  flutter_native_splash: ^2.4.1

flutter:
  assets:
    - assets/images/
    - assets/icons/
    - assets/icons/clothes/
    - assets/illustrations/
    # SVG versions (add only if you use flutter_svg)
    - assets/images/svg/
    - assets/icons/svg/
    - assets/icons/clothes/svg/
    - assets/illustrations/svg/

  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Medium.ttf
          weight: 500
        - asset: assets/fonts/Poppins-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/app_icon/app_icon_1024.png"
  adaptive_icon_background: "#0B2A6F"
  adaptive_icon_foreground: "assets/app_icon/app_icon_foreground_1024.png"
  remove_alpha_ios: true

flutter_native_splash:
  color: "#0B2A6F"
  image: assets/images/3.0x/splash_logo.png
  android_12:
    color: "#0B2A6F"
    image: assets/app_icon/splash_android12_1152.png
```

Then run:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Using in code

```dart
// PNG (1x/2x/3x picked automatically)
Image.asset('assets/icons/clothes/saree.png', width: 48, height: 48);
Image.asset('assets/illustrations/empty_no_shops.png', width: 220);

// SVG
SvgPicture.asset('assets/icons/svg/verified.svg', width: 20);

// Make a line icon one colour (e.g. white on a navy button)
SvgPicture.asset('assets/icons/svg/free_pickup.svg',
    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn));
```

Sizes to use (in dp): icons 24, cloth icons 48 (inside a 64 dp tinted circle, as in the designs),
logo_mark 96, logo_full 96 high, splash_logo 160, illustrations at their PNG 1x size.

Cloth icon circle tints used in the designs: shirt `#EAF0FB`, suit `#FFF1E0`, saree `#FDE7EE`,
lehenga `#FFF1E0`, jacket `#E6F4EF`.

## Brand colours

```dart
class AppColors {
  static const navy      = Color(0xFF0B2A6F); // primary
  static const saffron   = Color(0xFFFF9933); // accent
  static const saffronDk = Color(0xFFE8700A); // accent text / pressed
  static const green     = Color(0xFF138808); // success
  static const greenText = Color(0xFF0F6E06); // success text
  static const cream     = Color(0xFFFFF8F0); // background
  static const ink       = Color(0xFF14213D); // text
  static const muted     = Color(0xFF5A6478); // secondary text
  static const line      = Color(0xFFEAE3D6); // borders
}
```

## Notes
- Customer app only. Partner and rider assets are not included.
- Shop photos and real cloth photos are not included: use the shop's own photos from your backend.
  Use `shop_storefront` as the placeholder when a shop has no photo.
- For map, chat, phone and other common UI icons, use Flutter's built-in Material Icons (rounded style).
