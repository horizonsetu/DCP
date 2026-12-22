import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// After delivery: rate the shop and the pickup/delivery.
class RateOrderViewModel extends BaseViewModel {
  RateOrderViewModel(this.order);

  final Order order;
  int shopRating = 0;
  int deliveryRating = 0;
  final Set<String> tags = {};
  static const tagOptions = [
    'Clean & crisp',
    'On time',
    'Well packed',
    'Fair price'
  ];

  bool get canSubmit => shopRating > 0 && deliveryRating > 0;

  void setShopRating(int v) {
    shopRating = v;
    notifyListeners();
  }

  void setDeliveryRating(int v) {
    deliveryRating = v;
    notifyListeners();
  }

  void toggleTag(String tag, bool on) {
    on ? tags.add(tag) : tags.remove(tag);
    notifyListeners();
  }

  /// TODO: send the rating to the API when AppConfig.useSampleData is false.
  void submit() {
    order.shopRating = shopRating;
    order.deliveryRating = deliveryRating;
    AppState.instance.changed();
    Modular.to.pop();
  }

  void close() => Modular.to.pop();
}
