import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';
import 'partner_widgets.dart';
import 'payouts_viewmodel.dart';

/// P5 · Partner: payouts (tab inside PartnerShellView).
class PayoutsView extends StatelessWidget {
  const PayoutsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PayoutsViewModel>.reactive(
      viewModelBuilder: () => PayoutsViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  static final _money = NumberFormat.decimalPattern('en_IN');
  static String inr(int v) => '\u20B9${_money.format(v)}';

  Widget _build(BuildContext context, PayoutsViewModel model) {
    final s = model.state;
    final o = model.explainOrder;
    final split = o == null ? null : PayoutSplit(o.bill);
    return Column(children: [
      const PartnerTopBar(title: 'Payouts'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            // Next payout
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(20)),
              child: Stack(children: [
                const Positioned(
                  right: -40,
                  top: -30,
                  child: SizedBox(
                      width: 160,
                      height: 160,
                      child: CustomPaint(painter: WheelPainter())),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'NEXT PAYOUT \u00B7 ${shortDate(s.nextPayoutDate).toUpperCase()}',
                            style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                                color: AppColors.saffron)),
                        const SizedBox(height: 6),
                        Text(inr(s.nextPayout),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.account_balance_outlined,
                              size: 14, color: AppColors.saffron),
                          const SizedBox(width: 6),
                          Text(
                              'To ${s.bank} \u00B7 ${s.nextPayoutOrders} orders',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11.5)),
                        ]),
                      ]),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _SmallStat(
                      label: 'In 24-hr window',
                      value: inr(s.inWindow),
                      color: AppColors.saffronDk)),
              const SizedBox(width: 12),
              Expanded(
                  child: _SmallStat(
                      label: 'Paid in ${model.monthName}',
                      value: inr(s.paidThisMonth),
                      color: partnerGreen)),
            ]),
            const SizedBox(height: 12),
            if (o != null && split != null)
              ShadowCard(
                child: Column(children: [
                  Row(children: [
                    Expanded(
                      child: Text('How #${o.id} is paid',
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w700)),
                    ),
                    const Tag('Sample'),
                  ]),
                  const SizedBox(height: 10),
                  _row('Bill (${o.count} clothes)', inr(split.bill)),
                  _row('DryClean Pe fee (${PayoutSplit.feePercent}%)',
                      '\u2212 ${inr(split.fee)}'),
                  _row('Porter pickup & delivery',
                      '\u2212 ${inr(PayoutSplit.porterCost)}'),
                  const Divider(height: 18),
                  _row('You get', inr(split.youGet),
                      bold: true, color: partnerGreen),
                  const SizedBox(height: 4),
                  const Text(
                      'Paid to your bank 24 hours after delivery, if no damage is reported.',
                      style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ]),
              ),
            const SizedBox(height: 12),
            ShadowCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Recent',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700)),
                    for (final p in s.payouts) ...[
                      _PayoutRow(entry: p),
                      if (p != s.payouts.last) const Divider(),
                    ],
                  ]),
            ),
            const SizedBox(height: 12),
            const SampleNote(
                'Fee and amounts are sample. Rules still to be decided.'),
          ],
        ),
      ),
    ]);
  }

  Widget _row(String a, String b, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
            child: Text(a,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                    color: color ?? AppColors.ink)),
          ),
          Text(b,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                  color: color ?? AppColors.ink)),
        ]),
      );
}

class _SmallStat extends StatelessWidget {
  const _SmallStat(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

class _PayoutRow extends StatelessWidget {
  const _PayoutRow({required this.entry});
  final PayoutEntry entry;

  @override
  Widget build(BuildContext context) {
    final paid = entry.paidOn != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: AppColors.navyTint,
              borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.receipt_long_outlined,
              size: 18, color: AppColors.navy),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('#${entry.orderId} \u00B7 ${entry.clothes} clothes',
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text('Delivered ${shortDate(entry.deliveredOn)}',
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(PayoutsView.inr(entry.amount),
              style:
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          paid
              ? Tag('Paid ${entry.paidOn!.day} ${monthName(entry.paidOn!)}',
                  bg: const Color(0xFFE8F5E9), fg: partnerGreen)
              : const Tag('In 24-hr window'),
        ]),
      ]),
    );
  }
}
