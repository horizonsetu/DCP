import 'package:flutter/material.dart';

import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'common.dart';

/// "4 items · ₹510   PAID" card reused on several order screens.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final p = order.pickup;
    final when = p.time == 'Now'
        ? 'Pickup now'
        : 'Pickup ${dayName(p.day)}, ${p.day.day} · ${p.time}';
    return AppCard(
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: AppColors.saffronTint,
              borderRadius: BorderRadius.circular(12)),
          child:
              const Center(child: AssetIcon('hanger', color: AppColors.navy)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${order.pieceCount} items · ${rupees(order.total)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(when, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: order.isPaid ? AppColors.greenTint : AppColors.saffronTint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(order.isPaid ? 'PAID' : 'PAY AT DELIVERY',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: order.isPaid ? AppColors.greenText : AppColors.saffronDk,
              )),
        ),
      ]),
    );
  }
}

/// Expected delivery date, computed from the pickup day. Customer never picks this.
String expectedDelivery(Order o) {
  final d = o.pickup.day;
  if (o.offeredDate != null) return shortDate(o.offeredDate!);
  if (o.speed == DeliverySpeed.express) {
    return shortDate(d.add(const Duration(days: 2)));
  }
  return '${shortDate(d.add(const Duration(days: 4)))} – ${shortDate(d.add(const Duration(days: 5)))}';
}
