import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'rate_order_viewmodel.dart';

/// After delivery: rate the shop and the pickup/delivery. Report issues within 48 hours.
class RateOrderView extends StatelessWidget {
  const RateOrderView({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RateOrderViewModel>.reactive(
      viewModelBuilder: () => RateOrderViewModel(order),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, RateOrderViewModel model) {
    final o = model.order;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, actions: [
        IconButton(
            onPressed: model.close, icon: const Icon(Icons.close_rounded)),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
              child: Image.asset('assets/illustrations/success_delivered.png',
                  height: 120)),
          const SizedBox(height: 8),
          Center(child: Text('Clothes delivered!', style: t.headlineSmall)),
          Center(
            child: Text(
                '${o.pieceCount} items · Order #${o.id} · ${o.isPaid ? 'Paid' : 'Paid at delivery'} ${rupees(o.total)}',
                style: t.bodySmall),
          ),
          const SizedBox(height: 16),
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('How was ${o.shop.name}?', style: t.titleMedium),
              const SizedBox(height: 8),
              _Stars(value: model.shopRating, onChanged: model.setShopRating),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final tag in RateOrderViewModel.tagOptions)
                  FilterChip(
                    label: Text(tag),
                    selected: model.tags.contains(tag),
                    labelStyle: TextStyle(
                        color: model.tags.contains(tag)
                            ? Colors.white
                            : AppColors.ink),
                    onSelected: (on) => model.toggleTag(tag, on),
                  ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('How was pickup & delivery?', style: t.titleMedium),
              const SizedBox(height: 8),
              _Stars(
                  value: model.deliveryRating,
                  onChanged: model.setDeliveryRating),
            ]),
          ),
          const SizedBox(height: 12),
          const TextField(
              maxLines: 3,
              decoration:
                  InputDecoration(hintText: 'Anything else? (optional)')),
          const SizedBox(height: 12),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFC62828),
              alignment: Alignment.centerLeft,
            ),
            // TODO: open a report form (pick items, add photos). Shop is liable for damage or missing items.
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text(
                      'Report form goes here. Allowed within 48 hours of delivery.')),
            ),
            icon: const AssetIcon('report_issue', color: Color(0xFFC62828)),
            label: const Text('Report damage or missing item (within 48 h)',
                softWrap: true),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          icon: const Icon(Icons.send_rounded),
          label: const Text('Submit rating'),
          onPressed: !model.canSubmit
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Thanks for your rating!')));
                  model.submit();
                },
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 1; i <= 5; i++)
        IconButton(
          onPressed: () => onChanged(i),
          icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 34,
              color: i <= value ? AppColors.saffron : AppColors.line),
        ),
    ]);
  }
}
