import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';

/// P5 · Payouts: next payout, 24-hour window, how one order is paid, recent.
/// TODO: load payouts from the API when AppConfig.useSampleData is false.
class PayoutsViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();
  final state = PartnerState.instance;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String get monthName => _months[DateTime.now().month - 1];
  PartnerOrder? get explainOrder => state.explainOrder;

  void init() => state.addListener(notifyListeners);

  @override
  void dispose() {
    state.removeListener(notifyListeners);
    super.dispose();
  }
}
