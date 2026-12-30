import 'dart:async';

import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/foundation.dart';

/// Where a partner order is. The board tabs show arriving → done.
enum PartnerStage {
  request('New request'),
  arriving('Arriving'),
  atShop('At shop'),
  ready('Ready'),
  done('Done');

  final String label;
  const PartnerStage(this.label);
}

/// One cloth in a partner order, with the customer's answers and its tag.
class PartnerPiece {
  PartnerPiece({
    required this.item,
    required this.details,
    required this.tag,
    this.customerPhoto = false,
  });
  final ClothItem item;
  final ClothDetails details;
  final String tag; // DC1042-4, attached at the shop before cleaning
  final bool customerPhoto; // customer added a photo while ordering
  bool verified = false; // checked by the shop at intake

  String get fabricText => details.fabric;
  String get workText =>
      details.work.isEmpty || details.work.every((w) => w == 'None')
          ? 'No work'
          : details.work.join(', ');
  String get issuesText =>
      details.issues.isEmpty ? 'No issues' : details.issues.join(', ');
  bool get hasIssue => details.issues
      .any((i) => i != 'No issues' && i != ClothQuestions.dontKnow);

  /// "Coat + trousers" from the parts the customer picked, else the item note.
  String get partsText =>
      details.pieces.where((p) => p != ClothQuestions.dontKnow).join(' + ');
}

/// Porter pickup for a Ready order (shop → customer).
enum RiderStatus {
  none, // not requested yet
  searching, // asking riders near the shop
  coming, // a rider accepted, on the way to the shop
  noRider, // nobody accepted in time
}

/// The Porter rider who accepted a pickup.
class PorterRider {
  const PorterRider({
    required this.name,
    required this.trips,
    required this.rating,
    required this.bike,
    required this.phone,
  });
  final String name;
  final int trips;
  final double rating;
  final String bike;
  final String phone;

  String get initials => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0])
      .take(2)
      .join();
}

class PartnerOrder {
  PartnerOrder({
    required this.id,
    required this.pieces,
    required this.area,
    required this.distanceKm,
    required this.dropAt,
    required this.deliverBy,
    required this.stage,
    this.express = false,
    this.intakeOtp = '8352',
    this.respondBy,
    this.deliveredOn,
    this.customer = 'Neha K.',
  });
  final String id;
  final List<PartnerPiece> pieces;
  final String customer; // name the shop sees for the drop
  final String area;
  final double distanceKm;
  final DateTime dropAt; // Porter brings the clothes to the shop
  final DateTime deliverBy;
  final bool express;
  final String intakeOtp; // the Porter driver tells this at the shop
  PartnerStage stage;
  DateTime? respondBy; // new requests only
  DateTime? deliveredOn;

  // Porter pickup (Ready → delivered).
  RiderStatus riderStatus = RiderStatus.none;
  DateTime? riderAskedAt;
  DateTime? riderAcceptedAt;
  PorterRider? rider;
  bool get porterRequested => riderStatus != RiderStatus.none;

  int get bill => pieces.fold(0, (a, p) => a + p.item.pricePerPiece);
  int get count => pieces.length;
  int get verifiedCount => pieces.where((p) => p.verified).length;
}

/// Money for one order. Fee and Porter cost are SAMPLE rules (still to be decided).
class PayoutSplit {
  PayoutSplit(this.bill);
  final int bill;
  static const feePercent = 10;
  static const porterCost = 80;
  int get fee => (bill * feePercent / 100).round();
  int get youGet => bill - fee - porterCost;
}

class PayoutEntry {
  const PayoutEntry({
    required this.orderId,
    required this.clothes,
    required this.amount,
    required this.deliveredOn,
    this.paidOn,
  });
  final String orderId;
  final int clothes;
  final int amount;
  final DateTime deliveredOn;
  final DateTime? paidOn; // null → still in the 24-hour window
}

/// Shop partner session + sample data. Swap for the partner API later.
/// TODO: load the shop, orders and payouts from the API when AppConfig.useSampleData is false.
class PartnerState extends ChangeNotifier {
  PartnerState._();
  static final PartnerState instance = PartnerState._();

  // Shop profile (view only in the app; changed by support).
  final shop = Sample.shops.first;
  String ownerFirst = 'Ramesh';
  String ownerLast = 'Gupta';
  String phone = '9811122334';
  String email = 'shreedrycleaners@example.com';
  String gst = '07ABCDE1234F1Z5';
  String address1 = 'Shop 4, Main Market';
  String address2 = 'Okhla Vihar';
  String city = 'New Delhi';
  String state = 'Delhi';
  String pincode = '110025';
  String bank = 'HDFC Bank \u2022\u20224521';
  int ordersDone = 128;
  String replyTime = '5 min';

  String get ownerName => '$ownerFirst $ownerLast'.trim();

  /// Logged-in partner from verify OTP (or the cache at splash).
  void applyUser(AuthUser user) {
    final parts = user.name.trim().split(RegExp(r'\s+'));
    if (user.name.trim().isNotEmpty) {
      ownerFirst = parts.first;
      ownerLast = parts.skip(1).join(' ');
    }
    if (user.phone.isNotEmpty) phone = user.phone;
    if (user.email.isNotEmpty) email = user.email;
    notifyListeners();
  }

  String get phoneText => '+91 ${phone.substring(0, 5)} ${phone.substring(5)}';

  bool available = true;
  void setAvailable(bool value) {
    available = value;
    notifyListeners();
  }

  /// Time the shop has to answer a new request.
  static const replyWindow = Duration(minutes: 5);

  late final List<PartnerOrder> orders = _sampleOrders();
  late final List<PayoutEntry> payouts = _samplePayouts();

  PartnerOrder? get pendingRequest =>
      orders.where((o) => o.stage == PartnerStage.request).firstOrNull;

  List<PartnerOrder> inStage(PartnerStage s) =>
      orders.where((o) => o.stage == s).toList();

  int get activeCount => orders
      .where((o) =>
          o.stage == PartnerStage.arriving ||
          o.stage == PartnerStage.atShop ||
          o.stage == PartnerStage.ready)
      .length;

  int get dueTodayCount {
    final now = DateTime.now();
    return orders
        .where((o) =>
            o.stage != PartnerStage.done &&
            o.stage != PartnerStage.request &&
            o.deliverBy.year == now.year &&
            o.deliverBy.month == now.month &&
            o.deliverBy.day == now.day)
        .length;
  }

  void accept(PartnerOrder o) {
    o.stage = PartnerStage.arriving;
    o.respondBy = null;
    notifyListeners();
  }

  /// Declined or timed out: the customer is offered other shops.
  void drop(PartnerOrder o) {
    orders.remove(o);
    notifyListeners();
  }

  void received(PartnerOrder o) {
    o.stage = PartnerStage.atShop;
    notifyListeners();
  }

  void markReady(PartnerOrder o) {
    o.stage = PartnerStage.ready;
    notifyListeners();
  }

  // ---- Porter pickup ----
  /// How long riders are asked before "No rider yet".
  static const riderSearchWindow = Duration(minutes: 3);

  /// SAMPLE: a rider accepts after this long.
  static const sampleRiderAcceptsAfter = Duration(seconds: 20);

  /// SAMPLE: rider's time to reach the shop after accepting.
  static const riderEtaMinutes = 12;

  static const _sampleRider = PorterRider(
    name: 'Ravi Kumar',
    trips: 312,
    rating: 4.8,
    bike: 'DL 3S AB 1234',
    phone: '9876543210',
  );

  Timer? _riderTimer;
  final _riderEvents = StreamController<String>.broadcast();

  /// Messages like "Ravi accepted pickup for #DC1037" for a toast.
  Stream<String> get riderEvents => _riderEvents.stream;

  /// Ask riders near the shop (also used for "Try again").
  /// TODO: call the Porter API when AppConfig.useSampleData is false.
  void requestPorter(PartnerOrder o) {
    o
      ..riderStatus = RiderStatus.searching
      ..riderAskedAt = DateTime.now()
      ..riderAcceptedAt = null
      ..rider = null;
    _watchRiders();
    notifyListeners();
  }

  void cancelPorter(PartnerOrder o) {
    o
      ..riderStatus = RiderStatus.none
      ..riderAskedAt = null
      ..riderAcceptedAt = null
      ..rider = null;
    _watchRiders();
    notifyListeners();
  }

  void riderAccepted(PartnerOrder o, [PorterRider rider = _sampleRider]) {
    o
      ..riderStatus = RiderStatus.coming
      ..riderAcceptedAt = DateTime.now()
      ..rider = rider;
    _riderEvents.add(
        '${rider.name.split(' ').first} accepted the pickup for #${o.id}.');
    _watchRiders();
    notifyListeners();
  }

  void noRiderFound(PartnerOrder o) {
    o.riderStatus = RiderStatus.noRider;
    _riderEvents.add('No rider accepted #${o.id}. You can try again.');
    _watchRiders();
    notifyListeners();
  }

  Duration riderWaited(PartnerOrder o) => o.riderAskedAt == null
      ? Duration.zero
      : DateTime.now().difference(o.riderAskedAt!);

  /// Minutes until the rider reaches the shop (at least 1).
  int riderEta(PartnerOrder o) {
    final since = o.riderAcceptedAt == null
        ? 0
        : DateTime.now().difference(o.riderAcceptedAt!).inMinutes;
    return (riderEtaMinutes - since).clamp(1, riderEtaMinutes);
  }

  /// One timer while any order is searching; off otherwise.
  void _watchRiders() {
    final searching = orders.any((o) => o.riderStatus == RiderStatus.searching);
    if (!searching) {
      _riderTimer?.cancel();
      _riderTimer = null;
    } else {
      _riderTimer ??=
          Timer.periodic(const Duration(seconds: 1), (_) => _checkRiders());
    }
  }

  void _checkRiders() {
    for (final o in orders
        .where((o) => o.riderStatus == RiderStatus.searching)
        .toList()) {
      final waited = riderWaited(o);
      if (AppConfig.useSampleData && waited >= sampleRiderAcceptsAfter) {
        riderAccepted(o);
      } else if (waited >= riderSearchWindow) {
        noRiderFound(o);
      }
    }
  }

  /// DEMO ONLY: in the real app delivery is confirmed by the customer's OTP.
  void delivered(PartnerOrder o) {
    o.stage = PartnerStage.done;
    o.deliveredOn = DateTime.now();
    o.riderStatus = RiderStatus.none;
    _watchRiders();
    payouts.insert(
        0,
        PayoutEntry(
            orderId: o.id,
            clothes: o.count,
            amount: PayoutSplit(o.bill).youGet,
            deliveredOn: o.deliveredOn!));
    notifyListeners();
  }

  // ---- Payouts ----
  int get inWindow =>
      payouts.where((p) => p.paidOn == null).fold(0, (a, p) => a + p.amount);

  /// SAMPLE: paid to the bank so far this month.
  int get paidThisMonth => 8450;

  /// Next payout: orders still in the 24-hr window + SAMPLE ₹861 already cleared.
  int get nextPayout => 861 + inWindow;
  int get nextPayoutOrders => payouts.where((p) => p.paidOn == null).length + 2;
  DateTime get nextPayoutDate => DateTime.now().add(const Duration(days: 1));

  /// "How #DC1042 is paid": the latest delivered order, else the sample request.
  PartnerOrder? get explainOrder =>
      orders.where((o) => o.stage == PartnerStage.done).firstOrNull ??
      orders.firstOrNull;

  // ---- Sample data ----
  static ClothItem _item(String id) =>
      Sample.shops.first.menu.firstWhere((i) => i.id == id);

  static const _plain =
      ClothDetails(fabric: 'Cotton', work: ['None'], issues: ['No issues']);

  List<PartnerOrder> _sampleOrders() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int d, [int h = 0, int m = 0]) =>
        today.add(Duration(days: d, hours: h, minutes: m));
    List<PartnerPiece> pieces(
            String id, List<(String, ClothDetails, bool)> l) =>
        [
          for (var i = 0; i < l.length; i++)
            PartnerPiece(
                item: _item(l[i].$1),
                details: l[i].$2,
                tag: '$id-${i + 1}',
                customerPhoto: l[i].$3),
        ];

    return [
      PartnerOrder(
        id: 'DC1042',
        stage: PartnerStage.request,
        respondBy: now.add(replyWindow),
        area: 'Okhla Vihar',
        distanceKm: 1.2,
        dropAt: day(1, 15, 30),
        deliverBy: day(5),
        pieces: pieces('DC1042', [
          ('shirt', _plain, false),
          ('shirt', _plain, false),
          (
            'trousers',
            const ClothDetails(
                fabric: ClothQuestions.dontKnow,
                work: ['None'],
                issues: ['No issues']),
            false
          ),
          (
            'suit',
            const ClothDetails(
                pieces: ['Coat', 'Trousers'],
                fabric: 'Wool',
                work: ['None'],
                issues: ['Stain'],
                note: 'Tea stain on right sleeve'),
            true
          ),
        ]),
      ),
      PartnerOrder(
        id: 'DC1041',
        stage: PartnerStage.arriving,
        area: 'Jamia Nagar',
        distanceKm: 2.1,
        dropAt: day(0, 15, 30),
        deliverBy: day(4),
        pieces: pieces('DC1041', [
          ('shirt', _plain, false),
          ('trousers', _plain, false),
          (
            'suit',
            const ClothDetails(
                pieces: ['Coat', 'Trousers'],
                fabric: 'Wool',
                work: ['None'],
                issues: ['No issues']),
            false
          ),
          ('shirt', _plain, true),
        ]),
      ),
      PartnerOrder(
        id: 'DC1039',
        stage: PartnerStage.arriving,
        express: true,
        intakeOtp: '4410',
        area: 'Batla House',
        distanceKm: 2.8,
        dropAt: day(0, 16, 15),
        deliverBy: day(2),
        pieces: pieces('DC1039', [
          (
            'kurta',
            const ClothDetails(
                fabric: 'Silk', work: ['Embroidery'], issues: ['No issues']),
            false
          ),
          ('shirt', _plain, false),
        ]),
      ),
      for (final (id, items, d) in [
        ('DC1037', ['shirt', 'shirt', 'trousers'], 0),
        ('DC1036', ['saree'], 1),
        ('DC1035', ['blanket', 'curtains'], 2),
      ])
        PartnerOrder(
          id: id,
          stage: PartnerStage.atShop,
          area: 'Sarita Vihar',
          distanceKm: 2.4,
          dropAt: day(-2, 11),
          deliverBy: day(d),
          pieces: pieces(id, [for (final i in items) (i, _plain, false)]),
        )..pieces.forEach((p) => p.verified = true),
      PartnerOrder(
        id: 'DC1031',
        stage: PartnerStage.ready,
        customer: 'Aman S.',
        area: 'Zakir Nagar',
        distanceKm: 1.9,
        dropAt: day(-4, 12),
        deliverBy: day(1),
        pieces: pieces('DC1031', [
          ('suit', _plain, false),
          ('lehenga', _plain, false),
          ('shirt', _plain, false),
          ('shirt', _plain, false),
          ('trousers', _plain, false),
          ('kurta', _plain, false),
        ]),
      )..pieces.forEach((p) => p.verified = true),
      PartnerOrder(
        id: 'DC1028',
        stage: PartnerStage.done,
        area: 'Okhla Vihar',
        distanceKm: 1.2,
        dropAt: day(-7, 10),
        deliverBy: day(-2),
        deliveredOn: day(-2, 17),
        pieces: pieces('DC1028', [
          ('shirt', _plain, false),
          ('trousers', _plain, false),
          ('kurta', _plain, false),
        ]),
      )..pieces.forEach((p) => p.verified = true),
    ];
  }

  List<PayoutEntry> _samplePayouts() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      PayoutEntry(
          orderId: 'DC1033',
          clothes: 4,
          amount: 379,
          deliveredOn: today.subtract(const Duration(days: 1))),
      PayoutEntry(
          orderId: 'DC1031',
          clothes: 6,
          amount: 612,
          deliveredOn: today.subtract(const Duration(days: 3)),
          paidOn: today.subtract(const Duration(days: 2))),
      PayoutEntry(
          orderId: 'DC1028',
          clothes: 3,
          amount: 249,
          deliveredOn: today.subtract(const Duration(days: 4)),
          paidOn: today.subtract(const Duration(days: 3))),
    ];
  }
}
