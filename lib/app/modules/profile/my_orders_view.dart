import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/order_summary_card.dart';
import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'my_orders_viewmodel.dart';

/// My orders. Shown as the Orders tab in HomeShellView (inTabs: true),
/// or as its own page at AppRoutes.myOrders.
class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key, this.inTabs = false});
  final bool inTabs;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MyOrdersViewModel>.reactive(
      viewModelBuilder: () => MyOrdersViewModel(inTabs: inTabs),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, MyOrdersViewModel model) {
    final active = model.active;
    final past = model.past;
    final list = model.showPast ? past : active;
    return Scaffold(
      body: SafeArea(
        bottom: !inTabs,
        child: Column(children: [
          PageHeader(
            title: 'My orders',
            subtitle: 'Track, rate or report an issue',
            onBack: model.back,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: _Tabs(
              active: active.length,
              past: past.length,
              showPast: model.showPast,
              onChanged: model.setTab,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                _section(model.showPast ? 'PAST ORDERS' : 'ACTIVE'),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 30, bottom: 20),
                    child: Column(children: [
                      Image.asset('assets/illustrations/empty_no_orders.png',
                          height: 140),
                      const SizedBox(height: 8),
                      Text(
                          model.showPast
                              ? 'No past orders yet'
                              : 'No active orders',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Text('Pick a shop on Home to place an order.',
                          style:
                              TextStyle(fontSize: 10, color: AppColors.muted)),
                    ]),
                  ),
                for (final o in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: model.showPast
                        ? _PastCard(
                            order: o,
                            onTap: () => model.open(o),
                            onRate: () => model.rate(o))
                        : _ActiveCard(order: o, onTrack: () => model.open(o)),
                  ),
                const SizedBox(height: 4),
                const SampleNote('All orders, shops and amounts are sample.'),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(text,
            style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
      );
}

/// Active (n) | Past (n)
class _Tabs extends StatelessWidget {
  const _Tabs(
      {required this.active,
      required this.past,
      required this.showPast,
      required this.onChanged});
  final int active;
  final int past;
  final bool showPast;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool on, bool value) => Expanded(
          child: GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.navy : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                      color: on ? Colors.white : AppColors.ink)),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: const Color(0xFFF0EADF),
          borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        tab('Active ($active)', !showPast, false),
        tab('Past ($past)', showPast, true),
      ]),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({required this.order, required this.onTrack});
  final Order order;
  final VoidCallback onTrack;

  /// The 5 progress bars after the shop accepts.
  static const _steps = [
    OrderStatus.accepted,
    OrderStatus.pickedUp,
    OrderStatus.atShop,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  /// Bold part, rest of the line.
  (String, String) get _statusLine => switch (order.status) {
        OrderStatus.waitingForShop => ('Waiting for the shop', ' to accept'),
        OrderStatus.newDateOffered => (
            'Shop offered a new date',
            ' · tap to reply'
          ),
        OrderStatus.findingShop => (
            'Shop could not take it',
            ' · choose another'
          ),
        OrderStatus.accepted => (
            'Porter is on the way',
            ' for pickup · about 12 min'
          ),
        OrderStatus.pickedUp => ('Picked up', ' · on the way to the shop'),
        OrderStatus.atShop => ('At the shop', ' · being cleaned'),
        OrderStatus.outForDelivery => (
            'Out for delivery',
            ' · share OTP at your door'
          ),
        OrderStatus.delivered => ('Delivered', ''),
      };

  bool get _isTracking => _steps.contains(order.status);

  @override
  Widget build(BuildContext context) {
    final o = order;
    final (bold, rest) = _statusLine;
    final current = _steps.indexOf(o.status); // -1 before the shop accepts
    final showOtp = o.status.index <= OrderStatus.accepted.index;
    return ShadowCard(
      onTap: onTrack,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: AppColors.saffronTint,
                borderRadius: BorderRadius.circular(14)),
            child: Image.asset('assets/illustrations/shop_storefront.png'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.shop.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              Text('#${o.id} · ${o.pieceCount} items · ${rupees(o.total)}',
                  style:
                      const TextStyle(fontSize: 10.5, color: AppColors.muted)),
            ]),
          ),
          o.isPaid
              ? const Tag('PAID',
                  bg: AppColors.greenTint, fg: AppColors.greenText)
              : const Tag('PAY AT DELIVERY'),
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: AppColors.saffronTint,
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const AssetIcon('porter_bike',
                size: 20, color: AppColors.saffronDk),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(TextSpan(
                style: const TextStyle(fontSize: 11.5, color: AppColors.ink),
                children: [
                  TextSpan(
                      text: bold,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: rest),
                ],
              )),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          for (var i = 0; i < _steps.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: i < current
                      ? AppColors.green
                      : i == current
                          ? AppColors.saffron
                          : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Text.rich(TextSpan(
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              children: [
                const TextSpan(text: 'Expected delivery '),
                TextSpan(
                    text: expectedDelivery(o),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.ink)),
              ],
            )),
          ),
          if (showOtp)
            Text.rich(TextSpan(
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              children: [
                const TextSpan(text: 'Pickup OTP '),
                TextSpan(
                    text: o.pickupOtp,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.navy)),
              ],
            )),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: onTrack,
          icon: const Icon(Icons.navigation_outlined,
              size: 18, color: AppColors.saffron),
          label: Text(_isTracking ? 'Track order' : 'View order'),
        ),
      ]),
    );
  }
}

class _PastCard extends StatelessWidget {
  const _PastCard(
      {required this.order, required this.onTap, required this.onRate});
  final Order order;
  final VoidCallback onTap;
  final VoidCallback onRate;

  static const _tints = [
    AppColors.greenTint,
    AppColors.saffronTint,
    AppColors.navyTint,
  ];

  @override
  Widget build(BuildContext context) {
    final o = order;
    final icons = o.items.keys.map((i) => i.iconAsset).toSet().take(3).toList();
    final d = o.pickup.day;
    return ShadowCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      onTap: onTap,
      child: Column(children: [
        Row(children: [
          SizedBox(
            width: 34.0 + 26 * (icons.length - 1),
            height: 40,
            child: Stack(children: [
              for (var i = 0; i < icons.length; i++)
                Positioned(
                  left: 26.0 * i,
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: _tints[i % _tints.length],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: Image.asset(icons[i]),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.shop.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              Text(
                  '#${o.id} · ${o.pieceCount} items · ${d.day} ${monthName(d)}',
                  style:
                      const TextStyle(fontSize: 10.5, color: AppColors.muted)),
            ]),
          ),
          Text(rupees(o.total),
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 10),
        Row(children: [
          const Tag('Delivered',
              icon: Icons.check_rounded,
              bg: AppColors.greenTint,
              fg: AppColors.greenText),
          const Spacer(),
          if (o.shopRating != null)
            Tag('Rated ★ ${o.shopRating}',
                bg: AppColors.greenTint, fg: AppColors.greenText)
          else
            GestureDetector(
              onTap: onRate,
              child: const Text('Rate order',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.saffronDk,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.saffronDk)),
            ),
        ]),
      ]),
    );
  }
}
