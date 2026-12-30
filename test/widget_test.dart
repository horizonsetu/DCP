import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/modules/shop/checkout_viewmodel.dart';
import 'package:dryclean_pe_customer/app/modules/home/home_viewmodel.dart';
import 'package:dryclean_pe_customer/app/modules/profile/pin_location_viewmodel.dart';
import 'package:dryclean_pe_customer/app/modules/partner/partner_widgets.dart';
import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/helpers/api_loader.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/places_service.dart';
import 'package:dryclean_pe_customer/main.dart';

/// Answers API calls in tests: path → (HTTP status, JSON body).
class FakeApi implements HttpClientAdapter {
  FakeApi(this.routes);

  /// path → (status, body), or a function of the request returning that.
  final Map<String, Object> routes;
  final calls = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls.add(options);
    final hit = routes.entries
        .where((e) => options.uri.path.endsWith(e.key))
        .firstOrNull;
    final value = hit?.value ?? (404, {'message': 'Not found'});
    final (int status, Map<String, dynamic> body) = value is Function
        ? value(options)
        : value as (int, Map<String, dynamic>);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

final otpSent = FakeApi({
  '/auth/otp/send': (
    200,
    {
      'message': 'OTP sent',
      'phone': '9898909090',
      'resend_in': 30,
      'expires_in': 300
    }
  ),
  // Registered user; echoes the phone + role that were sent.
  '/auth/otp/verify': (RequestOptions o) => (
        200,
        {
          'registered': true,
          'token': '3|testtoken',
          'role': (o.data as Map)['role'],
          'user': {
            'id': 8,
            'name': 'Aarav Sharma',
            'phone': (o.data as Map)['phone'],
            'email': 'aarav.sharma@example.com',
            'avatar': null,
          },
        }
      ),
});

void main() {
  setUp(() {
    ApiServices.debugHttpAdapter = otpSent;
    // No stored token → splash routes to login.
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    // connectivity_plus: report wifi.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (call) async => ['wifi'],
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (call) async => null,
    );
  });

  testWidgets('Login → OTP → Home → shop → checkout → order flow',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // phone size
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Widget tests draw text with square test glyphs (wider than Poppins),
    // so a few rows overflow here but not on a device. Ignore only those.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('RenderFlex overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    // flutter_modular resolves routes asynchronously: give it a real tick.
    Future<void> settle() async {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
    }

    // Scroll into view (above the bottom action bar), tap, wait for navigation.
    Future<void> tapText(String text) async {
      final finder = find.text(text).first;
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await settle();
    }

    // Real async work (API + secure storage): wait for the next screen.
    Future<void> waitFor(Finder f) async {
      for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pumpAndSettle();
      }
    }

    // Splash → no stored token → login (via flutter_modular).
    await tester.pumpWidget(const DryCleanPeApp());
    // Let the splash finish its async start-up (storage read + modular navigate).
    for (var i = 0; i < 5 && find.text('Get OTP').evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }
    expect(find.text('Get OTP'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '9898909090');
    await tester.pump();
    await tester.tap(find.text('Get OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
    expect(
        otpSent.calls.last.data, {'phone': '9898909090', 'role': 'customer'});

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(find.text('Verify & continue'));
    await waitFor(find.text('Shree Dry Cleaners'));
    expect(find.text('Shree Dry Cleaners'), findsOneWidget);
    expect(otpSent.calls.last.uri.path, '/api/v1/auth/otp/verify');
    expect(otpSent.calls.last.data,
        {'phone': '9898909090', 'role': 'customer', 'otp': '123456'});
    expect(
        await const FlutterSecureStorage().read(key: 'token'), '3|testtoken');
    expect(await const FlutterSecureStorage().read(key: 'role'), 'customer');

    // Later API calls carry the saved token; the login calls did not.
    expect(otpSent.calls.last.headers['Authorization'], isNull);
    await tester.runAsync(() => Modular.get<ApiServices>().getUserInfo());
    expect(otpSent.calls.last.uri.path, '/api/v1/user/profile');
    expect(otpSent.calls.last.headers['Authorization'], 'Bearer 3|testtoken');

    // "What do you want cleaned?" → category module (Sarees).
    await tapText('Sarees');
    expect(find.text('Shops near Okhla Vihar'), findsOneWidget);
    expect(find.text('3 shops clean sarees '), findsOneWidget);
    expect(find.text('Sorted by Recommended. Prices are per saree.'),
        findsOneWidget);
    expect(find.text('Saree from ₹150'), findsNWidgets(3));
    // Switch category on the same page.
    await tapText('Shirts');
    expect(find.text('Shirt from ₹60'), findsNWidgets(3));
    // Back to Home.
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await settle();
    expect(find.text('Shops near Okhla Vihar'), findsNothing);

    // "View all" → every category → open one (Curtains) → back.
    expect(find.text('Curtains'), findsNothing); // Home shows 5
    expect(find.byType(TextField), findsNothing); // no search on Home
    await tapText('View all');
    expect(find.text('9 categories'), findsOneWidget);
    expect(find.text('From \u20B960'), findsOneWidget); // Shirts
    expect(find.byType(TextField), findsOneWidget); // search lives here
    await tester.enterText(find.byType(TextField), 'silk');
    await settle();
    expect(find.text('Sarees'), findsOneWidget); // via "Saree (silk …)"
    expect(find.text('Shirts'), findsNothing);
    await tester.enterText(find.byType(TextField), 'xyz');
    await settle();
    expect(find.textContaining('No match for'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await settle();
    await tapText('Curtains');
    expect(find.text('Shops near Okhla Vihar'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await settle();
    expect(find.text('9 categories'), findsOneWidget);
    await tester.pageBack();
    await settle();
    expect(find.text('9 categories'), findsNothing);

    // Home filters: quick chips, Sort sheet, Filters sheet.
    expect(find.text('3 dry cleaners near you '), findsOneWidget);
    await tapText('Express');
    expect(find.text('2 dry cleaners near you '), findsOneWidget);
    await tapText('Express');
    expect(find.text('Sort'), findsNothing); // no Sort chip
    expect(find.text('Nearest'), findsNothing); // no Nearest chip
    await tapText('Filters');
    await tapText('Within 2 km');
    expect(find.text('Show 1 shop'), findsOneWidget);
    await tapText('Show 1 shop');
    expect(find.text('1 dry cleaner near you '), findsOneWidget);
    await tapText('Filters');
    await tapText('Clear all');
    await tapText('Show 3 shops');
    expect(find.text('3 dry cleaners near you '), findsOneWidget);
    // Cloth type: "See all" → search + multi-select → back in Filters.
    await tapText('Filters');
    expect(find.text('+3 more'), findsOneWidget); // 6 shown of 9
    await tapText('See all (9)');
    expect(find.text('Search cloth type'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cur');
    await settle();
    expect(find.text('Kurtas'), findsNothing);
    await tapText('Curtains');
    await tester.enterText(find.byType(TextField), '');
    await settle();
    await tapText('Kurtas');
    await tapText('Done \u00B7 2 selected');
    expect(find.text('Search cloth type'), findsNothing);
    expect(find.text('Curtains'), findsOneWidget); // picked → shown as pill
    expect(find.text('+3 more'), findsOneWidget); // 2 picked + 4 others shown
    await tapText('Clear all');
    await tapText('Close');

    // home module → shop module: open a shop, add a shirt.
    await tapText('Shree Dry Cleaners');
    expect(find.text('Choose pickup'), findsNothing);
    // ADD opens the "add cloth" sheet; every part starts on "Don't know",
    // so Add item works straight away.
    await tapText('ADD');
    expect(find.text('Add item · ₹60'), findsOneWidget);
    final addItem = find.ancestor(
        of: find.text('Add item · ₹60'),
        matching: find.byWidgetPredicate((w) => w is FilledButton));
    expect(tester.widget<FilledButton>(addItem).onPressed, isNotNull);
    expect(
        find.textContaining('The pickup rider checks every cloth at pickup.',
            findRichText: true),
        findsOneWidget);
    // Photo "Add" (bottom of the sheet) → popup with Camera / Gallery.
    await tester.scrollUntilVisible(find.text('Add'), 200,
        scrollable: find.byType(Scrollable).last);
    await tapText('Add');
    expect(find.text('Add a photo'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    await tapText('Cancel');
    expect(find.text('Add a photo'), findsNothing);

    await tapText('Add item · ₹60');
    expect(find.text('Add item · ₹60'), findsNothing);
    expect(find.text('Choose pickup'), findsOneWidget);
    expect(find.text('1 item added · ₹60'), findsOneWidget);

    // shop → checkout → orders module (request sent).
    await tapText('Choose pickup');
    expect(find.text('Send request'), findsOneWidget);
    expect(find.text('Free by Porter'), findsNothing);
    expect(find.text('Pickup date'), findsOneWidget);
    expect(find.text('7\u20138 PM'), findsOneWidget);

    // "Now" hides the slots (only during 10 AM – 8 PM).
    final h = DateTime.now().hour;
    if (h >= 10 && h < 20) {
      await tapText('Now');
      expect(find.text('Pickup time'), findsNothing);
      expect(find.textContaining('rider comes in', findRichText: true),
          findsOneWidget);
    }

    // "More dates" → calendar limited to one month; pick tomorrow + 1 week.
    await tapText('More');
    expect(find.text('Select pickup date'), findsOneWidget);
    final inAWeek = DateTime.now().add(const Duration(days: 8));
    if (inAWeek.month == DateTime.now().month) {
      // Same calendar page (month) as the one that opens.
      await tester.tap(find.text('${inAWeek.day}').last);
      await tester.pumpAndSettle();
    }
    await tapText('Done');
    expect(find.text('Select pickup date'), findsNothing);
    expect(find.textContaining('Pickup on'), findsOneWidget);
    await tapText('7\u20138 PM');
    expect(find.textContaining('\u00B7 7\u20138 PM', findRichText: true),
        findsOneWidget);
    await tapText('Send request');
    expect(find.text('Request sent'), findsOneWidget);

    // Shop declines → "Choose another shop" → auto-assign → waiting again.
    await tapText('Shop declines');
    expect(find.text('Choose another shop'), findsOneWidget);
    expect(find.text('Shree Dry Cleaners can\u2019t take your order right now'),
        findsOneWidget);
    expect(find.text('Best match'), findsOneWidget);
    expect(find.text('Send request'), findsNWidgets(2)); // 2 other shops
    await tapText('Assign');
    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('Waiting for Royal Fabric Care'), findsOneWidget);

    // Shop accepts → tracking, step through to delivered → rate.
    await tapText('Shop accepts');
    for (var i = 0; i < 4; i++) {
      await tapText('Demo: move to next step');
    }
    await tapText('Rate your order');
    expect(find.text('Clothes delivered!'), findsOneWidget);

    // Close rating → back on Home (shop + checkout were removed from the stack).
    await tester.tap(find.byIcon(Icons.close_rounded));
    await settle();
    expect(find.text('Shree Dry Cleaners'), findsOneWidget);

    // Stop the OTP resend timer cleanly.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'Shop partner: login → available → request → accept → intake → tabs',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('RenderFlex overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    Future<void> settle() async {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
    }

    Future<void> tapText(String text) async {
      final finder = find.text(text).first;
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await settle();
    }

    // Real async work (API + secure storage): wait for the next screen.
    Future<void> waitFor(Finder f) async {
      for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pumpAndSettle();
      }
    }

    await tester.pumpWidget(const DryCleanPeApp());
    for (var i = 0; i < 5 && find.text('Get OTP').evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }

    // Login: switch to Shop partner.
    await tapText('Shop partner');
    expect(find.text('Register as partner'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '9811122334');
    await tester.pump();
    await tapText('Log in with OTP');
    expect(otpSent.calls.last.data, {'phone': '9811122334', 'role': 'shop'});
    expect(find.text('SHOP PARTNER'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tapText('Verify & log in');
    await waitFor(find.text('Ready to take orders?'));
    expect(otpSent.calls.last.data,
        {'phone': '9811122334', 'role': 'shop', 'otp': '123456'});

    // PL4 → P2 board.
    expect(find.text('Ready to take orders?'), findsOneWidget);
    await tapText('Continue to orders');
    expect(find.text('New dry-clean request'), findsOneWidget);

    // P1: open the request and accept it.
    await tapText('New dry-clean request');
    expect(find.text('Cloth details from customer'), findsOneWidget);
    await tapText('Accept request');
    expect(find.text('Verify intake OTP'), findsWidgets);
    expect(find.text('New dry-clean request'), findsNothing);

    // P3: clothes arrived. OTP from the sample hint.
    await tapText('Verify intake OTP');
    expect(find.text('Clothes arrived'), findsOneWidget);
    final hint = tester.widget<Text>(find.textContaining('sample: ')).data!;
    final otp = RegExp(r'\d{4}').firstMatch(hint)!.group(0)!;
    await tester.enterText(find.byType(TextField), otp);
    await tester.pump();
    expect(find.text('OTP matched \u00B7 bag handed over'), findsOneWidget);

    // P4: open the first cloth; going back marks it checked.
    await tester.tap(find.byType(ClothLine).first);
    await settle();
    expect(find.text('CUSTOMER SAID'), findsOneWidget);
    await tapText('Back to clothes list');
    expect(find.text('Checked'), findsOneWidget);
    while (find.text('Check').evaluate().isNotEmpty) {
      await tapText('Check');
    }
    final confirm = find.textContaining('items received');
    expect(confirm, findsOneWidget);
    await tester.tap(confirm);
    await settle();
    expect(find.text('Clothes arrived'), findsNothing);

    // Ready → Request Porter pickup → waiting → no rider → try again → rider coming.
    await tapText('Ready');
    await tapText('Request Porter pickup');
    expect(find.text('Rider requested'), findsOneWidget);
    expect(find.text('Waiting for a rider to accept'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Demo: no rider'), 200,
        scrollable: find.byType(Scrollable).first);
    await tapText('Demo: no rider');
    expect(find.text('No rider accepted this time'), findsOneWidget);
    await tester.tap(find.text('Try again').last);
    await settle();
    expect(find.text('Waiting for a rider to accept'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Demo: rider accepts'), 200,
        scrollable: find.byType(Scrollable).first);
    await tapText('Demo: rider accepts');
    expect(find.text('Ravi accepted your request'), findsOneWidget);
    expect(find.text('DL 3S AB 1234'), findsOneWidget);
    await tapText('Back to orders');
    expect(find.text('Rider is coming'), findsOneWidget);

    await tapText('Payouts');
    expect(find.text('Recent'), findsOneWidget);
    await tapText('Profile');
    expect(find.text('Shop is available'), findsOneWidget);
    await tapText('Shop details');
    expect(find.text('Address line 1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  group('Verify OTP API', () {
    test('reads registered, token, role and user', () {
      final r = OtpVerifyResult.fromJson({
        'registered': true,
        'token': '3|ht7kx5',
        'role': 'customer',
        'user': {
          'id': 8,
          'name': 'Aarav Sharma',
          'phone': '9876543210',
          'email': 'aarav.sharma@example.com',
          'avatar': null,
        },
      });
      expect(r.ok, isTrue);
      expect(r.registered, isTrue);
      expect(r.token, '3|ht7kx5');
      expect(r.user!.id, 8);
      expect(r.user!.name, 'Aarav Sharma');
      expect(r.user!.avatar, isNull);
    });

    test('wrong code (422): server message, nothing saved', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/auth/otp/verify': (422, {'message': 'Invalid or expired OTP.'}),
      });
      final r = await ApiServices().verifyLoginOtp('9876543210', '000000');
      expect(r.ok, isFalse);
      expect(r.message, 'Invalid or expired OTP.');
    });
  });

  group('Send OTP API', () {
    test('200: sends phone + role, reads resend_in / expires_in', () async {
      final api = FakeApi({
        '/auth/otp/send': (
          200,
          {
            'message': 'OTP sent',
            'phone': '9811155501',
            'resend_in': 45,
            'expires_in': 300
          }
        ),
      });
      ApiServices.debugHttpAdapter = api;
      final r = await ApiServices().sendLoginOtp('9811155501');
      expect(r.ok, isTrue);
      expect(r.resendIn, 45);
      expect(r.expiresIn, 300);
      final req = api.calls.single;
      expect(req.method, 'POST');
      expect(req.uri.toString(),
          'https://app.drycleanpe.com/api/v1/auth/otp/send');
      expect(req.data, {'phone': '9811155501', 'role': 'customer'});
    });

    test('4xx: shows the server message', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/auth/otp/send': (429, {'message': 'Too many requests. Try later.'}),
      });
      final r = await ApiServices().sendLoginOtp('9811155501');
      expect(r.ok, isFalse);
      expect(r.message, 'Too many requests. Try later.');
    });

    test('5xx: generic message', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/auth/otp/send': (500, {'message': 'Traceback ...'}),
      });
      final r = await ApiServices().sendLoginOtp('9811155501');
      expect(r.ok, isFalse);
      expect(r.message, isNot(contains('Traceback')));
    });
  });

  group('Pickup date & slots', () {
    CheckoutViewModel at(DateTime clock) => CheckoutViewModel(
        CheckoutArgs(shop: Sample.shops.first, cart: {}, details: {}),
        clock: clock);

    test('slot labels, 10 AM to 8 PM', () {
      expect(CheckoutViewModel.slotHours.map(slotLabel).toList(), [
        '10\u201311 AM',
        '11 AM\u201312 PM',
        '12\u20131 PM',
        '1\u20132 PM',
        '2\u20133 PM',
        '3\u20134 PM',
        '4\u20135 PM',
        '5\u20136 PM',
        '6\u20137 PM',
        '7\u20138 PM',
      ]);
    });

    test('bookable for one month from today', () {
      final m = at(DateTime(2026, 12, 21, 9));
      expect(m.lastDay, DateTime(2027, 1, 21));
      expect(m.isDayOpen(DateTime(2027, 1, 21)), isTrue);
      expect(m.isDayOpen(DateTime(2027, 1, 22)), isFalse);
      expect(m.isDayOpen(DateTime(2026, 12, 20)), isFalse);
      expect(oneMonthAfter(DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
    });

    test('today: only slots not started yet', () {
      final m = at(DateTime(2026, 12, 21, 13, 30));
      expect(m.day, DateTime(2026, 12, 21));
      expect(m.hour, 14); // first open slot
      expect(m.isSlotOpen(13), isFalse);
      m.pickHour(12); // ignored
      expect(m.hour, 14);
      m.pickDay(DateTime(2026, 12, 22));
      expect(m.isSlotOpen(10), isTrue);
    });

    test('Now: only 10 AM – 8 PM; a slot or day turns it off', () {
      expect(at(DateTime(2026, 12, 21, 9, 59)).nowOpen, isFalse);
      expect(at(DateTime(2026, 12, 21, 20)).nowOpen, isFalse);
      final m = at(DateTime(2026, 12, 21, 13, 30));
      m.pickDay(DateTime(2026, 12, 24));
      m.pickNow();
      expect(m.isNow, isTrue);
      expect(m.day, DateTime(2026, 12, 21));
      m.pickHour(16);
      expect(m.isNow, isFalse);
      m.pickNow();
      m.pickDay(DateTime(2026, 12, 22));
      expect(m.isNow, isFalse);
      final closed = at(DateTime(2026, 12, 21, 21));
      closed.pickNow(); // ignored
      expect(closed.isNow, isFalse);
    });

    test('after 7 PM today is closed, defaults to tomorrow 10 AM', () {
      final m = at(DateTime(2026, 12, 21, 19, 5));
      expect(m.isDayOpen(DateTime(2026, 12, 21)), isFalse);
      expect(m.day, DateTime(2026, 12, 22));
      expect(m.hour, 10);
    });
  });

  test('Home filters', () {
    final cats = Sample.categories;
    final near = Sample.shops.first; // 1.2 km, 4.7, express
    final far = Sample.shops.last; // 3.1 km, 4.4, no express
    expect(const ShopFilters(maxKm: 2).matches(near, cats), isTrue);
    expect(const ShopFilters(maxKm: 2).matches(far, cats), isFalse);
    expect(const ShopFilters(minRating: 4.5).matches(far, cats), isFalse);
    expect(const ShopFilters(speed: SpeedFilter.express).matches(far, cats),
        isFalse);
    expect(const ShopFilters(speed: SpeedFilter.standard).matches(far, cats),
        isTrue);
    expect(
        const ShopFilters(clothTypes: {'Sarees', 'Curtains'})
            .matches(near, cats),
        isTrue);
    expect(
        const ShopFilters(maxKm: 5, minRating: 4, clothTypes: {'Suits'})
            .activeCount,
        3);
  });

  group('Pin address', () {
    const at = LatLng(28.5612, 77.2829);

    test('builds a short name and a clean address line', () {
      final p = PinLocationViewModel.placeFrom(
        Placemark(
          name: 'H7J2+3R', // plus code: skipped
          street: 'B-12, Main Road',
          subLocality: 'Okhla Vihar',
          subAdministrativeArea: 'South East Delhi',
          locality: 'New Delhi',
          administrativeArea: 'Delhi',
          postalCode: '110025',
        ),
        at,
      );
      expect(p.name, 'Okhla Vihar');
      expect((p.area, p.city, p.state, p.pincode),
          ('Okhla Vihar', 'New Delhi', 'Delhi', '110025'));
      expect(p.line,
          'B-12, Main Road, Okhla Vihar, South East Delhi, New Delhi 110025');
      expect((p.lat, p.lng), (28.5612, 77.2829));
    });

    test('drops repeated parts', () {
      final p = PinLocationViewModel.placeFrom(
        Placemark(
          name: 'Jasola',
          street: 'Jasola',
          subLocality: 'Jasola Vihar',
          locality: 'New Delhi',
          postalCode: '110025',
        ),
        at,
      );
      expect(p.line, 'Jasola Vihar, New Delhi 110025');
    });

    test('nothing known: falls back to "Pinned location"', () {
      final p = PinLocationViewModel.placeFrom(Placemark(), at);
      expect(p.name, 'Pinned location');
      expect(p.line, 'Pinned location');
    });
  });

  group('API loader', () {
    test('shown while a call runs, hidden after success', () async {
      int? during;
      ApiServices.debugHttpAdapter = FakeApi({
        '/auth/otp/send': (RequestOptions _) {
          during = ApiLoader.openCalls;
          return (200, <String, dynamic>{'message': 'OTP sent'});
        },
      });
      await ApiServices().sendLoginOtp('9811155501');
      expect(during, 1);
      expect(ApiLoader.openCalls, 0);
    });

    test('hidden after an error', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/auth/otp/send': (500, <String, dynamic>{'message': 'Server error'}),
      });
      await ApiServices().sendLoginOtp('9811155501');
      expect(ApiLoader.openCalls, 0);
    });

    test("extra {'loader': false} skips it", () async {
      int? during;
      ApiServices.debugHttpAdapter = FakeApi({
        '/quiet': (RequestOptions _) {
          during = ApiLoader.openCalls;
          return (200, <String, dynamic>{});
        },
      });
      final api = ApiServices();
      await api.apiConfig();
      await api.client
          .get('/quiet', options: Options(extra: {'loader': false}));
      expect(during, 0);
      expect(ApiLoader.openCalls, 0);
    });
  });

  group('Add address API', () {
    const address = Address(
      id: 'a9',
      type: AddressType.home,
      flat: 'Flat 12, 2nd floor',
      building: 'Green Residency',
      landmark: 'Near park gate',
      locality: 'Block B, Okhla Vihar, Jamia Nagar',
      contactName: 'Aarav Sharma',
      mobile: '9876543210',
      isDefault: true,
      lat: 28.559,
      lng: 77.2935,
      area: 'Okhla Vihar',
      city: 'New Delhi',
      state: 'Delhi',
      pincode: '110025',
    );

    // Bearer header after login: checked in the customer flow test.
    test('posts the Postman body', () async {
      final api = FakeApi({
        // Real response: 201 Created, the address itself with its id.
        '/customer/addresses': (
          201,
          <String, dynamic>{'id': 2, ...address.toApiJson()}
        ),
      });
      ApiServices.debugHttpAdapter = api;
      final r = await ApiServices().addAddress(address);

      final req = api.calls.single;
      expect(req.method, 'POST');
      expect(req.uri.toString(),
          'https://app.drycleanpe.com/api/v1/customer/addresses');
      expect(req.data, {
        'label': 'home',
        'contact_name': 'Aarav Sharma',
        'contact_phone': '9876543210',
        'flat': 'Flat 12, 2nd floor',
        'building': 'Green Residency',
        'landmark': 'Near park gate',
        'map_address': 'Block B, Okhla Vihar, Jamia Nagar',
        'area': 'Okhla Vihar',
        'city': 'New Delhi',
        'state': 'Delhi',
        'pincode': '110025',
        'lat': 28.559,
        'lng': 77.2935,
        'is_default': true,
      });
      expect(r.error, isNull);
      expect(r.address!.id, '2'); // server id
      expect(r.address!.city, 'New Delhi');
    });

    test('missing fields are kept from what was sent', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/customer/addresses': (
          200,
          <String, dynamic>{'id': 7, 'label': 'work', 'is_default': 0}
        ),
      });
      final r = await ApiServices().addAddress(address);
      expect(r.address!.id, '7');
      expect(r.address!.type, AddressType.work);
      expect(r.address!.isDefault, isFalse);
      expect(r.address!.flat, 'Flat 12, 2nd floor');
    });

    test('422: shows the server message', () async {
      ApiServices.debugHttpAdapter = FakeApi({
        '/customer/addresses': (
          422,
          <String, dynamic>{
            'message': 'The pincode field is required.',
            'errors': {
              'pincode': ['The pincode field is required.']
            },
          }
        ),
      });
      final r = await ApiServices().addAddress(address);
      expect(r.address, isNull);
      expect(r.error, 'The pincode field is required.');
    });
  });

  group('Places suggestions', () {
    const headers = {
      'X-Goog-Api-Key': 'AIzaTEST',
      'X-Android-Package': 'com.drycleanpe.app',
      'X-Android-Cert': 'FF89E970122E3C46D4E568F026ABA236E4F16C2C',
    };
    tearDown(() {
      PlacesService.debugHeaders = null;
      PlacesService.debugHttpAdapter = null;
      PlacesService.instance.endSession();
    });

    test('sends key, app identity, India + map bias; reads suggestions',
        () async {
      PlacesService.debugHeaders = headers;
      final api = FakeApi({
        '/v1/places:autocomplete': (
          200,
          <String, dynamic>{
            'suggestions': [
              {
                'placePrediction': {
                  'placeId': 'ChIJ1',
                  'text': {'text': 'Nehru Place, New Delhi, Delhi, India'},
                  'structuredFormat': {
                    'mainText': {'text': 'Nehru Place'},
                    'secondaryText': {'text': 'New Delhi, Delhi, India'},
                  },
                },
              },
              {'queryPrediction': {}}, // not a place: skipped
            ],
          }
        ),
      });
      PlacesService.debugHttpAdapter = api;

      final list = await PlacesService.instance
          .autocomplete('nehru pl', lat: 28.55, lng: 77.25);
      expect(list.single.main, 'Nehru Place');
      expect(list.single.secondary, 'New Delhi, Delhi, India');
      expect(list.single.full, 'Nehru Place, New Delhi, Delhi, India');

      final req = api.calls.single;
      expect(req.uri.toString(),
          'https://places.googleapis.com/v1/places:autocomplete');
      expect(req.headers['X-Goog-Api-Key'], 'AIzaTEST');
      expect(req.headers['X-Android-Package'], 'com.drycleanpe.app');
      expect(req.headers['X-Android-Cert'],
          'FF89E970122E3C46D4E568F026ABA236E4F16C2C');
      final body = req.data as Map;
      expect(body['input'], 'nehru pl');
      expect(body['includedRegionCodes'], ['in']);
      expect(body['locationBias']['circle']['center'],
          {'latitude': 28.55, 'longitude': 77.25});
      expect((body['sessionToken'] as String).length, 32);
    });

    test('same session until a place is chosen', () async {
      PlacesService.debugHeaders = headers;
      final api = FakeApi({
        '/v1/places:autocomplete': (200, <String, dynamic>{}),
      });
      PlacesService.debugHttpAdapter = api;
      await PlacesService.instance.autocomplete('nehr');
      await PlacesService.instance.autocomplete('nehru');
      PlacesService.instance.endSession();
      await PlacesService.instance.autocomplete('jasola');
      final tokens = [
        for (final c in api.calls) (c.data as Map)['sessionToken']
      ];
      expect(tokens[0], tokens[1]);
      expect(tokens[2], isNot(tokens[0]));
    });

    test('daily cap used up (429): empty list, no crash', () async {
      PlacesService.debugHeaders = headers;
      PlacesService.debugHttpAdapter = FakeApi({
        '/v1/places:autocomplete': (
          429,
          <String, dynamic>{
            'error': {'status': 'RESOURCE_EXHAUSTED'}
          }
        ),
      });
      expect(await PlacesService.instance.autocomplete('nehru'), isEmpty);
    });

    test('no request for under 3 letters or without a real key', () async {
      final api = FakeApi({});
      PlacesService.debugHttpAdapter = api;
      PlacesService.debugHeaders = headers;
      expect(await PlacesService.instance.autocomplete('ne'), isEmpty);
      PlacesService.debugHeaders = null; // no channel in tests = no key
      expect(await PlacesService.instance.autocomplete('nehru'), isEmpty);
      expect(api.calls, isEmpty);
    });
  });
}
