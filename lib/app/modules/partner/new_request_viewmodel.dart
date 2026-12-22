import 'dart:async';

import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'cloth_detail_viewmodel.dart';
import 'partner_state.dart';

/// P1 · New request: what the customer sent, Accept / Decline within 5 minutes.
/// TODO: call the API to accept / decline when AppConfig.useSampleData is false.
class NewRequestViewModel extends BaseViewModel {
  NewRequestViewModel(this.order);

  late ApiServices apiServices = Modular.get<ApiServices>();
  final state = PartnerState.instance;
  final PartnerOrder order;

  Timer? _timer;
  void Function(String message)? _toast;

  void init(void Function(String message) toast) {
    _toast = toast;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left == Duration.zero) {
        _timer?.cancel();
        if (order.stage == PartnerStage.request) {
          state.drop(order);
          _toast?.call('Time is up. #${order.id} went to another shop.');
          Modular.to.pop();
        }
        return;
      }
      notifyListeners();
    });
  }

  Duration get left {
    final d = (order.respondBy ?? DateTime.now()).difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String get leftText =>
      '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';

  bool get hasCustomerPhotos => order.pieces.any((p) => p.customerPhoto);

  void accept() {
    _timer?.cancel();
    state.accept(order);
    _toast?.call(
        'Accepted #${order.id}. Porter brings the clothes to your shop.');
    Modular.to.pop();
  }

  void decline() {
    _timer?.cancel();
    state.drop(order);
    _toast?.call('Declined #${order.id}. The customer will pick another shop.');
    Modular.to.pop();
  }

  void openCloth(int i) => Modular.to
      .pushNamed(AppRoutes.partnerCloth, arguments: PartnerClothArgs(order, i));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
