import 'dart:math' as math;

import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Route arguments for AppRoutes.checkout.
class CheckoutArgs {
  const CheckoutArgs(
      {required this.shop, required this.cart, required this.details});
  final Shop shop;
  final Map<ClothItem, int> cart; // shared with the shop screen
  final Map<ClothItem, List<ClothDetails>>
      details; // shared with the shop screen
}

/// Removes one piece of [item] from the cart and its last answers.
void removeLastPiece(Map<ClothItem, int> cart,
    Map<ClothItem, List<ClothDetails>> details, ClothItem item) {
  final qty = (cart[item] ?? 0) - 1;
  final list = details[item];
  if (list != null && list.isNotEmpty) list.removeLast();
  if (qty <= 0) {
    cart.remove(item);
    details.remove(item);
  } else {
    cart[item] = qty;
  }
}

/// "10–11 AM", "11 AM–12 PM", "12–1 PM" … for a 1-hour slot starting at [hour] (24h).
String slotLabel(int hour) {
  String h(int x) => '${x % 12 == 0 ? 12 : x % 12}';
  String ap(int x) => x < 12 || x == 24 ? 'AM' : 'PM';
  final end = hour + 1;
  return ap(hour) == ap(end)
      ? '${h(hour)}\u2013${h(end)} ${ap(end)}'
      : '${h(hour)} ${ap(hour)}\u2013${h(end)} ${ap(end)}';
}

/// Same day next month (21 Dec → 21 Jan). Clamped to the month's last day
/// (31 Jan → 28 Feb).
DateTime oneMonthAfter(DateTime d) {
  final lastOfNext = DateTime(d.year, d.month + 2, 0).day;
  return DateTime(d.year, d.month + 1, math.min(d.day, lastOfNext));
}

/// Review items → pick PICKUP slot → delivery speed → bill → payment → Send request.
/// The customer does not choose a delivery time; we only show the expected date.
class CheckoutViewModel extends BaseViewModel {
  CheckoutViewModel(CheckoutArgs args, {DateTime? clock})
      : shop = args.shop,
        cart = args.cart,
        details = args.details,
        _clock = clock ?? DateTime.now();

  late ApiServices apiServices = Modular.get<ApiServices>();

  /// Pickup slots are 1 hour each, from 10 AM to 8 PM.
  static const firstHour = 10;
  static const lastHour = 20;
  static final slotHours = [for (var h = firstHour; h < lastHour; h++) h];
  static const slotGroups = {
    'Morning': [10, 11],
    'Afternoon': [12, 13, 14, 15],
    'Evening': [16, 17, 18, 19],
  };

  /// Days shown as chips; any other day (up to one month ahead) via the calendar.
  static const quickDayCount = 3;

  /// "Now": a pickup rider comes as soon as the shop accepts.
  static const now = 'Now';
  static const nowEta = '30\u201360 min';
  static const nowEtaShort = '30\u201360m';

  final DateTime _clock;
  final Shop shop;
  final Map<ClothItem, int> cart;
  final Map<ClothItem, List<ClothDetails>> details;

  late final DateTime today = dateOnly(_clock);
  late final DateTime lastDay = oneMonthAfter(today);
  late final List<DateTime> quickDays = [
    for (var i = 0; i < quickDayCount; i++)
      DateTime(today.year, today.month, today.day + i)
  ];

  late DateTime day =
      todayOpen ? today : DateTime(today.year, today.month, today.day + 1);
  late int hour = _firstOpenHour;
  bool isNow = false;
  DeliverySpeed speed = DeliverySpeed.standard;
  PaymentMode payment = PaymentMode.payNow;

  int get expressFeeAmount => Sample.expressFee;

  /// Today can be picked while at least one slot is still ahead.
  bool get todayOpen => slotHours.any((h) => h > _clock.hour);

  /// Within today … one month from today, and today only if a slot is left.
  bool isDayOpen(DateTime d) {
    final x = dateOnly(d);
    if (x.isBefore(today) || x.isAfter(lastDay)) return false;
    return x != today || todayOpen;
  }

  /// Day the calendar opens on. It must be a day that can be picked: after
  /// "Now" between 7 and 8 PM, [day] is today but no slot is left today.
  DateTime get calendarDay => isDayOpen(day)
      ? day
      : (todayOpen ? today : DateTime(today.year, today.month, today.day + 1));

  /// A slot today is open only if it has not started yet.
  bool isSlotOpen(int h) => day != today || h > _clock.hour;

  /// The picked day is not one of the quick chips (it came from the calendar).
  bool get isCustomDay => !isNow && !quickDays.contains(day);

  /// "Now" works only during pickup hours (10 AM – 8 PM).
  bool get nowOpen => _clock.hour >= firstHour && _clock.hour < lastHour;

  String get pickupLabel => isNow
      ? 'now \u00B7 rider comes in $nowEta after the shop accepts'
      : '${shortDate(day)} \u00B7 ${slotLabel(hour)}';

  int get _firstOpenHour => slotHours.firstWhere(isSlotOpen);
  int get itemTotal =>
      cart.entries.fold(0, (s, e) => s + e.key.pricePerPiece * e.value);
  int get expressFee => speed == DeliverySpeed.express ? Sample.expressFee : 0;
  int get total => itemTotal + expressFee;

  String get standardBy =>
      'By ${shortDate(day.add(const Duration(days: 4)))} – ${shortDate(day.add(const Duration(days: 5)))}';
  String get expressBy => 'By ${shortDate(day.add(const Duration(days: 2)))}';

  /// One more piece, described on the "add cloth" sheet.
  void addPiece(ClothItem item, ClothDetails answers) {
    (details[item] ??= []).add(answers);
    cart[item] = (cart[item] ?? 0) + 1;
    notifyListeners();
  }

  /// One piece less; back to the shop when the cart is empty.
  void removePiece(ClothItem item) {
    removeLastPiece(cart, details, item);
    if (cart.isEmpty) {
      Modular.to.pop();
      return;
    }
    notifyListeners();
  }

  void pickNow() {
    if (!nowOpen) return;
    isNow = true;
    day = today;
    notifyListeners();
  }

  void pickDay(DateTime value) {
    if (!isDayOpen(value)) return;
    isNow = false;
    day = dateOnly(value);
    if (!isSlotOpen(hour)) hour = _firstOpenHour;
    notifyListeners();
  }

  void pickHour(int value) {
    if (!isSlotOpen(value)) return;
    isNow = false;
    hour = value;
    notifyListeners();
  }

  void setSpeed(DeliverySpeed value) {
    speed = value;
    notifyListeners();
  }

  void setPayment(PaymentMode value) {
    payment = value;
    notifyListeners();
  }

  void addMoreClothes() => Modular.to.pop();

  /// TODO: when AppConfig.useSampleData is false, create the order on the API first.
  void sendRequest() {
    final state = AppState.instance;
    final order = Order(
      id: state.newOrderId(),
      shop: shop,
      items: Map.of(cart),
      details: {for (final e in details.entries) e.key: List.of(e.value)},
      pickup: PickupSlot(day, isNow ? now : slotLabel(hour)),
      speed: speed,
      payment: payment,
      itemTotal: itemTotal,
      expressFee: expressFee,
    );
    state.addOrder(order);
    // Keep Home underneath, drop shop + checkout.
    Modular.to.pushNamedAndRemoveUntil(
        AppRoutes.requestSent, ModalRoute.withName(AppRoutes.home),
        arguments: order);
  }
}
