import 'package:stacked/stacked.dart';

/// Bottom tabs for the shop partner: Orders · Payouts · Profile.
class PartnerShellViewModel extends BaseViewModel {
  PartnerShellViewModel(this.tab);
  int tab;

  void setTab(int value) {
    tab = value;
    notifyListeners();
  }
}
