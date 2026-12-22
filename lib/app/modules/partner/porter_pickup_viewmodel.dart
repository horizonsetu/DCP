import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';
import 'package:url_launcher/url_launcher.dart';

import 'partner_state.dart';

/// Porter pickup for a Ready order: waiting for a rider → rider coming,
/// or no rider yet (try again / call support).
class PorterPickupViewModel extends BaseViewModel {
  PorterPickupViewModel(this.order);

  final state = PartnerState.instance;
  final PartnerOrder order;
  Timer? _clock;

  RiderStatus get status => order.riderStatus;
  PorterRider? get rider => order.rider;

  String get title => switch (status) {
        RiderStatus.coming => 'Rider is coming',
        RiderStatus.noRider => 'No rider yet',
        _ => 'Rider requested',
      };

  /// "0:48" since the request was sent.
  String get waitedText {
    final d = state.riderWaited(order);
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  int get etaMinutes => state.riderEta(order);

  /// Steps: Request sent → Rider accepts → Picks up clothes. 0-based current.
  int get step => status == RiderStatus.coming ? 2 : 1;

  void init() {
    state.addListener(_onState);
    // Ticks the waiting clock and the ETA.
    _clock =
        Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
  }

  void _onState() {
    // Cancelled (or delivered) elsewhere: nothing to show here.
    if (status == RiderStatus.none) {
      _clock?.cancel();
      Modular.to.pop();
      return;
    }
    notifyListeners();
  }

  void cancelRequest() {
    state.removeListener(_onState);
    state.cancelPorter(order);
    Modular.to.pop();
  }

  void tryAgain() => state.requestPorter(order);

  /// DEMO ONLY: there is no Porter API yet.
  void demoAccept() => state.riderAccepted(order);
  void demoNoRider() => state.noRiderFound(order);

  void backToOrders() => Modular.to.pop();

  /// False if no app could place the call.
  Future<bool> callRider() => _call(rider?.phone ?? '');
  Future<bool> callSupport() => _call(AppConstants.SUPPORT_PHONE);

  Future<bool> _call(String phone) async {
    if (phone.isEmpty) return false;
    try {
      return await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    state.removeListener(_onState);
    super.dispose();
  }
}
