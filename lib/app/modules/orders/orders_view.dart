import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'orders_viewmodel.dart';

/// Orders tab (shown inside HomeShellView).
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrdersViewModel>.reactive(
      viewModelBuilder: () => OrdersViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, OrdersViewModel model) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Builder(
        builder: (context) {
          final orders = model.orders;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Your orders', style: t.titleLarge),
              const SizedBox(height: 12),
              if (orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(children: [
                    Image.asset('assets/illustrations/empty_no_orders.png',
                        height: 160),
                    const SizedBox(height: 8),
                    Text('No orders yet', style: t.titleMedium),
                    Text('Pick a shop on Home to place your first order.',
                        style: t.bodySmall),
                  ]),
                ),
              for (final o in orders)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => model.openOrder(o),
                    child: AppCard(
                      child: Row(children: [
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('#${o.id} · ${o.shop.name}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    '${o.pieceCount} items · ${rupees(o.total)}',
                                    style: t.bodySmall),
                              ]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: o.status == OrderStatus.delivered
                                ? AppColors.greenTint
                                : AppColors.saffronTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(o.status.label,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: o.status == OrderStatus.delivered
                                    ? AppColors.greenText
                                    : AppColors.saffronDk,
                              )),
                        ),
                      ]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
