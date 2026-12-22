import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/order_summary_card.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'order_tracking_viewmodel.dart';

/// Live order status. Steps follow the agreed flow:
/// accepted → Porter pickup (OTP) → at shop (OTP + item check) → out for delivery → delivered.
class OrderTrackingView extends StatelessWidget {
  const OrderTrackingView({super.key, required this.order});
  final Order order;

  static const _steps = [
    (OrderStatus.accepted, 'Request accepted', 'Shop said yes'),
    (
      OrderStatus.pickedUp,
      'Picked up from your home',
      'Porter checks count, confirmed by OTP'
    ),
    (
      OrderStatus.atShop,
      'Received at shop',
      'Items counted, photos & tags (e.g. DC1042-1)'
    ),
    (OrderStatus.outForDelivery, 'Out for delivery', 'OTP at your door'),
    (OrderStatus.delivered, 'Delivered', ''),
  ];

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrderTrackingViewModel>.reactive(
      viewModelBuilder: () => OrderTrackingViewModel(order),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, OrderTrackingViewModel model) {
    return Builder(
      builder: (context) {
        final o = model.order;
        final t = Theme.of(context).textTheme;
        final current = o.status.index;

        return Scaffold(
          appBar: AppBar(
            title:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Order #${o.id}'),
              Text('${o.shop.name} · ${o.pieceCount} items',
                  style: t.bodySmall),
            ]),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatusHero(order: o),
              const SizedBox(height: 12),
              if (o.status == OrderStatus.accepted ||
                  o.status == OrderStatus.outForDelivery) ...[
                _OtpCard(
                  title: o.status == OrderStatus.accepted
                      ? 'PICKUP OTP'
                      : 'DELIVERY OTP',
                  sub: o.status == OrderStatus.accepted
                      ? 'Share with the Porter after counting items'
                      : 'Share with the Porter when you get your clothes',
                  otp: o.status == OrderStatus.accepted ? o.pickupOtp : '8253',
                ),
                const SizedBox(height: 12),
              ],
              AppCard(
                child: Column(children: [
                  for (final (status, title, sub) in _steps)
                    _TimelineRow(
                      title: title,
                      sub: status == OrderStatus.delivered
                          ? 'Expected ${expectedDelivery(o)}'
                          : sub,
                      done: current > status.index ||
                          o.status == OrderStatus.delivered,
                      active: current == status.index &&
                          o.status != OrderStatus.delivered,
                    ),
                ]),
              ),
              const SizedBox(height: 12),
              OrderSummaryCard(order: o),
              if (!o.isPaid) ...[
                const SizedBox(height: 12),
                InfoBox(
                  icon: Icons.payments_outlined,
                  tint: AppColors.saffronTint,
                  iconColor: AppColors.saffronDk,
                  text:
                      'Pay ${rupees(o.total)} to the Porter at delivery, in cash or online.',
                ),
              ],
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: o.status == OrderStatus.delivered
                ? FilledButton(
                    onPressed: model.rateOrder,
                    child: const Text('Rate your order'),
                  )
                : OutlinedButton(
                    // DEMO ONLY: in the real app these updates come from Porter / the shop.
                    onPressed: model.nextStep,
                    child: const Text('Demo: move to next step'),
                  ),
          ),
        );
      },
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final (title, sub, img) = switch (order.status) {
      OrderStatus.accepted => (
          'Porter is on the way',
          'Pickup from your home',
          'porter_on_the_way'
        ),
      OrderStatus.outForDelivery => (
          'Porter is bringing your clothes',
          'Arriving today',
          'porter_on_the_way'
        ),
      OrderStatus.delivered => (
          'Clothes delivered!',
          'Thanks for using DryClean Pe',
          'success_delivered'
        ),
      _ => (
          order.status.label,
          'Expected delivery ${expectedDelivery(order)}',
          'waiting_for_shop'
        ),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
            const SizedBox(height: 4),
            Text(sub,
                style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
          ]),
        ),
        Image.asset('assets/illustrations/$img.png', height: 80),
      ]),
    );
  }
}

class _OtpCard extends StatelessWidget {
  const _OtpCard({required this.title, required this.sub, required this.otp});
  final String title;
  final String sub;
  final String otp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.saffronTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.saffron, width: 1.5),
      ),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.saffronDk)),
            Text(sub,
                style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          ]),
        ),
        Text(otp.split('').join(' '),
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
      ]),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow(
      {required this.title,
      required this.sub,
      required this.done,
      required this.active});
  final String title;
  final String sub;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final icon = done
        ? const Icon(Icons.check_circle_rounded,
            color: AppColors.green, size: 22)
        : active
            ? const Icon(Icons.radio_button_checked_rounded,
                color: AppColors.saffronDk, size: 22)
            : const Icon(Icons.radio_button_unchecked_rounded,
                color: AppColors.line, size: 22);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                  fontWeight:
                      done || active ? FontWeight.w600 : FontWeight.w400,
                  color: done || active ? AppColors.ink : AppColors.muted,
                )),
            if (sub.isNotEmpty)
              Text(sub, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]),
    );
  }
}
