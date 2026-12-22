import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';

/// P2 · Orders board: stats, stage tabs, order cards, new-request banner.
/// TODO: load orders + get new requests by push when AppConfig.useSampleData is false.
class OrdersBoardViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();
  final state = PartnerState.instance;

  static const tabs = [
    PartnerStage.arriving,
    PartnerStage.atShop,
    PartnerStage.ready,
    PartnerStage.done,
  ];
  PartnerStage tab = PartnerStage.arriving;

  Timer? _timer;
  StreamSubscription<String>? _riderEvents;
  void Function(String message)? _toast;

  void init(void Function(String message) toast) {
    _toast = toast;
    state.addListener(notifyListeners);
    // The pickup screen already shows the change; toast only elsewhere.
    _riderEvents = state.riderEvents.listen((m) {
      if (!Modular.to.path.startsWith(AppRoutes.partnerPorter)) _toast?.call(m);
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Unanswered requests expire and go to another shop.
  void _tick() {
    final r = state.pendingRequest;
    if (r == null) return;
    if (requestLeft(r) == Duration.zero) {
      state.drop(r);
      _toast?.call('#${r.id} went to another shop (no reply in 5 minutes).');
    }
    notifyListeners();
  }

  Duration requestLeft(PartnerOrder o) {
    final left = (o.respondBy ?? DateTime.now()).difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  PartnerOrder? get request => state.pendingRequest;
  List<PartnerOrder> get orders => state.inStage(tab);
  int countOf(PartnerStage s) => state.inStage(s).length;

  void setTab(PartnerStage s) {
    tab = s;
    notifyListeners();
  }

  void openRequest(PartnerOrder o) =>
      Modular.to.pushNamed(AppRoutes.partnerRequest, arguments: o);

  void verifyIntake(PartnerOrder o) =>
      Modular.to.pushNamed(AppRoutes.partnerIntake, arguments: o);

  /// At shop / ready / done: the same clothes list, view only.
  void openOrder(PartnerOrder o) =>
      Modular.to.pushNamed(AppRoutes.partnerIntake, arguments: o);

  void markReady(PartnerOrder o) {
    state.markReady(o);
    _toast?.call(
        '#${o.id} is ready. Request a Porter pickup from the Ready tab.');
  }

  /// Ask riders, then show the pickup screen (waiting / coming / no rider).
  void requestPorter(PartnerOrder o) {
    state.requestPorter(o);
    openPorter(o);
  }

  void openPorter(PartnerOrder o) =>
      Modular.to.pushNamed(AppRoutes.partnerPorter, arguments: o);

  /// "Waiting 0:48" on the Ready card while riders are asked.
  String waitedText(PartnerOrder o) {
    final d = state.riderWaited(o);
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  /// DEMO ONLY: delivery is confirmed by the customer's OTP in the real app.
  void demoDelivered(PartnerOrder o) {
    state.delivered(o);
    _toast?.call('#${o.id} delivered. Payout after the 24-hour window.');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _riderEvents?.cancel();
    state.removeListener(notifyListeners);
    super.dispose();
  }
}
