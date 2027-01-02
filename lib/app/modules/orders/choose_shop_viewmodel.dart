import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/sample_data.dart';
import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/catalog_state.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// Another shop that can take the same clothes, priced with its own menu.
class ShopOption {
  const ShopOption({
    required this.shop,
    required this.items,
    required this.itemTotal,
    required this.expressFee,
  });
  final Shop shop;
  final Map<ClothItem, int> items; // this shop's menu items, same quantities
  final int itemTotal;
  final int expressFee;

  int get total => itemTotal + expressFee;
  bool get express => expressFee > 0;
}

/// Shown when the shop declines or does not reply in time.
/// The customer picks another shop (or lets us pick), or cancels for a full refund.
/// TODO: when AppConfig.useSampleData is false, load suggestions and re-assign via the API.
class ChooseShopViewModel extends BaseViewModel {
  ChooseShopViewModel(this.order);

  late ApiServices apiServices = Modular.get<ApiServices>();

  final Order order;
  Duration get replyWindow => Sample.shopReplyWindow;

  /// Best rated first, then nearest. Only shops that have every item.
  late final List<ShopOption> options = _buildOptions();
  ShopOption? get bestMatch => options.isEmpty ? null : options.first;

  String deliveryText(ShopOption o) => o.express ? '2 days' : '4\u20135 days';

  /// New total minus what the order costs now (+ pay more, − refund).
  int difference(ShopOption o) => o.total - order.total;

  /// Paid orders whose price changes need the customer's OK first.
  bool needsConfirm(ShopOption o) => order.isPaid && difference(o) != 0;

  List<ShopOption> _buildOptions() {
    final list = <ShopOption>[];
    for (final s in CatalogState.instance.shops) {
      if (s.id == order.shop.id || !s.onApp) continue;
      final items = <ClothItem, int>{};
      for (final e in order.items.entries) {
        final match = s.menu.where((i) => i.id == e.key.id).firstOrNull;
        if (match == null) break;
        items[match] = e.value;
      }
      if (items.length != order.items.length) continue;
      final itemTotal =
          items.entries.fold(0, (a, e) => a + e.key.pricePerPiece * e.value);
      final express = order.speed == DeliverySpeed.express && s.hasExpress;
      list.add(ShopOption(
        shop: s,
        items: items,
        itemTotal: itemTotal,
        expressFee: express ? Sample.expressFee : 0,
      ));
    }
    list.sort((a, b) {
      final r = b.shop.rating.compareTo(a.shop.rating);
      return r != 0 ? r : a.shop.distanceKm.compareTo(b.shop.distanceKm);
    });
    return list;
  }

  /// Same order (id, pickup, payment, answers) with the new shop → wait for its reply.
  void sendTo(ShopOption o) {
    final byId = {for (final i in o.items.keys) i.id: i};
    final next = Order(
      id: order.id,
      shop: o.shop,
      items: Map.of(o.items),
      details: {
        for (final e in order.details.entries)
          if (byId[e.key.id] != null) byId[e.key.id]!: List.of(e.value)
      },
      pickup: order.pickup,
      speed: o.express ? DeliverySpeed.express : DeliverySpeed.standard,
      payment: order.payment,
      itemTotal: o.itemTotal,
      expressFee: o.expressFee,
      pickupOtp: order.pickupOtp,
    );
    AppState.instance.replace(order, next);
    Modular.to.pushReplacementNamed(AppRoutes.requestSent, arguments: next);
  }

  void cancelAndRefund() {
    AppState.instance.remove(order);
    Modular.to.popUntil(ModalRoute.withName(AppRoutes.home));
  }
}
