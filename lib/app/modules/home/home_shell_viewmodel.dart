import 'package:flutter/foundation.dart';
import 'package:stacked/stacked.dart';

/// Which bottom tab is selected. Any screen inside the tabs can switch tab,
/// e.g. Profile → "My orders" calls `HomeTabs.open(HomeTabs.orders)`.
class HomeTabs {
  static const home = 0;
  static const orders = 1;
  static const profile = 2;

  static final current = ValueNotifier<int>(home);

  /// Goes up on every tab tap, also on the tab already selected (the tabs
  /// stay alive in an IndexedStack, so e.g. Profile reloads on this).
  static final opened = ValueNotifier<int>(0);

  static void open(int tab) {
    current.value = tab;
    opened.value++;
  }
}

class HomeShellViewModel extends BaseViewModel {
  HomeShellViewModel(int initialTab) {
    HomeTabs.current.value = initialTab;
    HomeTabs.current.addListener(notifyListeners);
  }

  int get tab => HomeTabs.current.value;

  void setTab(int value) => HomeTabs.open(value);

  @override
  void dispose() {
    HomeTabs.current.removeListener(notifyListeners);
    super.dispose();
  }
}
