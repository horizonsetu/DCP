import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/order_summary_card.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'shop_replied_viewmodel.dart';

/// Shop offered a new delivery date with a message. Customer accepts or picks another shop.
class ShopRepliedView extends StatelessWidget {
  const ShopRepliedView({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ShopRepliedViewModel>.reactive(
      viewModelBuilder: () => ShopRepliedViewModel(order),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, ShopRepliedViewModel model) {
    final t = Theme.of(context).textTheme;
    final o = model.order;
    final oldDate = model.oldDate;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Shop replied'),
          Text('Order #${o.id}', style: t.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const AssetIcon('hanger', color: AppColors.navy, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.shop.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const Text('can’t make your delivery date',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.saffronDk,
                                fontWeight: FontWeight.w500)),
                      ]),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(12)),
                child: Text('“${o.shopMessage}”',
                    style: const TextStyle(fontStyle: FontStyle.italic)),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _DateBox(
                        label: 'Your date',
                        date: shortDate(oldDate),
                        struck: true)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward_rounded,
                      color: AppColors.saffronDk),
                ),
                Expanded(
                    child: _DateBox(
                        label: 'New date', date: shortDate(o.offeredDate!))),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          OrderSummaryCard(order: o),
          const SizedBox(height: 12),
          InfoBox(
            text:
                'Price and pickup time stay the same. If you choose another shop'
                '${o.isPaid ? ', your ${rupees(o.total)} is refunded in full' : ', nothing is charged'}.',
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            label: const Text('Accept new date'),
            onPressed: model.acceptNewDate,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: model.chooseAnotherShop,
            child: const Text('Choose another shop'),
          ),
        ]),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox(
      {required this.label, required this.date, this.struck = false});
  final String label;
  final String date;
  final bool struck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: struck ? AppColors.white : AppColors.saffronTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: struck ? AppColors.line : AppColors.saffron,
            width: struck ? 1 : 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 9, color: AppColors.muted)),
        Text(date,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              decoration: struck ? TextDecoration.lineThrough : null,
              color: struck ? AppColors.muted : AppColors.ink,
            )),
      ]),
    );
  }
}
