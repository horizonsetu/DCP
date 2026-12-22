import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/order_summary_card.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'request_sent_viewmodel.dart';

/// Waiting for the shop to Accept / Decline / Offer a new date.
/// The "Demo" buttons stand in for the shop's reply (it will come from your backend / push).
class RequestSentView extends StatelessWidget {
  const RequestSentView({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RequestSentViewModel>.reactive(
      viewModelBuilder: () => RequestSentViewModel(order),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, RequestSentViewModel model) {
    final t = Theme.of(context).textTheme;
    final o = model.order;
    final total = model.replyWindow.inSeconds;
    final mm = model.left.inMinutes.toString().padLeft(2, '0');
    final ss = (model.left.inSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Request sent'),
          Text('Order #${o.id}', style: t.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(children: [
              SizedBox(
                width: 160,
                height: 160,
                child: Stack(fit: StackFit.expand, children: [
                  CircularProgressIndicator(
                    value: model.left.inSeconds / total,
                    strokeWidth: 10,
                    color: AppColors.saffronDk,
                    backgroundColor: AppColors.saffronTint,
                  ),
                  Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('$mm:$ss',
                          style: const TextStyle(
                              fontSize: 30, fontWeight: FontWeight.w700)),
                      Text('left to respond', style: t.bodySmall),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Text('Waiting for ${o.shop.name}',
                  style: t.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(
                  'They can accept, or suggest a new delivery date. We’ll notify you right away.',
                  style: t.bodySmall,
                  textAlign: TextAlign.center),
            ]),
          ),
          const SizedBox(height: 12),
          OrderSummaryCard(order: o),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              _row('Expected delivery', expectedDelivery(o)),
            ]),
          ),
          const SizedBox(height: 12),
          InfoBox(
            icon: Icons.autorenew_rounded,
            tint: AppColors.greenTint,
            iconColor: AppColors.greenText,
            text:
                'No reply in ${minutesText(model.replyWindow)} (sample)? We’ll show you other shops'
                '${o.isPaid ? ' and refund you in full' : ''}.',
          ),
          const SizedBox(height: 20),
          const Text('DEMO ONLY: pretend to be the shop',
              style: TextStyle(
                  fontSize: 9, color: AppColors.muted, letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ActionChip(
                label: const Text('Shop accepts'), onPressed: model.accept),
            ActionChip(
                label: const Text('Shop offers new date'),
                onPressed: model.offerNewDate),
            ActionChip(
                label: const Text('Shop declines'),
                onPressed: () => model.noReply(declined: true)),
          ]),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFC62828)),
          onPressed: model.cancelRequest,
          icon: const Icon(Icons.close_rounded),
          label: const Text('Cancel request'),
        ),
      ),
    );
  }

  Widget _row(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Text(a, style: const TextStyle(color: AppColors.muted)),
          const Spacer(),
          Text(b, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );
}
