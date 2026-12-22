import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'choose_shop_viewmodel.dart';

const _red = Color(0xFFC62828);

/// Shop declined / did not reply → pick another shop, auto-assign, or cancel.
class ChooseShopView extends StatelessWidget {
  const ChooseShopView({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChooseShopViewModel>.reactive(
      viewModelBuilder: () => ChooseShopViewModel(order),
      builder: (context, model, child) => _build(context, model),
    );
  }

  /// Price changed on a paid order → show the difference before sending.
  Future<void> _send(
      BuildContext context, ChooseShopViewModel model, ShopOption o) async {
    if (model.needsConfirm(o)) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => _PriceChangeDialog(model: model, option: o),
      );
      if (ok != true) return;
    }
    model.sendTo(o);
  }

  Future<void> _cancel(BuildContext context, ChooseShopViewModel model) async {
    final o = model.order;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel this order?'),
        content: Text(o.isPaid
            ? 'Your ${rupees(o.total)} will be refunded in full to your original payment method.'
            : 'Nothing was charged for this order.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep order')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (ok == true) model.cancelAndRefund();
  }

  Widget _build(BuildContext context, ChooseShopViewModel model) {
    final t = Theme.of(context).textTheme;
    final o = model.order;
    final best = model.bestMatch;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Choose another shop'),
          Text('Order #${o.id}', style: t.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // What happened
          _IconCard(
            color: AppColors.saffronTint,
            icon: Icons.schedule_rounded,
            iconColor: AppColors.saffronDk,
            title: '${o.shop.name} can\u2019t take your order right now',
            body:
                '${o.shopDeclined ? 'They declined your request.' : 'They didn\u2019t reply in ${minutesText(model.replyWindow)}.'}'
                ' Pick another shop below, or let us choose one for you.',
          ),
          const SizedBox(height: 12),

          if (best != null) ...[
            // Auto-assign
            _AutoAssignCard(onAssign: () => _send(context, model, best)),
            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text('SUGGESTED SHOPS NEAR YOU (SAMPLE)',
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted)),
            ),
            for (final s in model.options) ...[
              _ShopCard(
                option: s,
                best: s == best,
                pieces: o.pieceCount,
                delivery: model.deliveryText(s),
                onSend: () => _send(context, model, s),
              ),
              const SizedBox(height: 12),
            ],
          ] else ...[
            AppCard(
              child: Column(children: [
                Image.asset('assets/illustrations/empty_no_shops.png',
                    height: 110),
                const SizedBox(height: 8),
                Text('No other shop near you has all these items',
                    style: t.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text('You can cancel for a full refund, or try again later.',
                    style: t.bodySmall, textAlign: TextAlign.center),
              ]),
            ),
            const SizedBox(height: 12),
          ],

          // Money is safe
          _IconCard(
            color: AppColors.greenTint,
            icon: Icons.verified_user_outlined,
            iconColor: AppColors.greenText,
            body: o.isPaid
                ? 'Your ${rupees(o.total)} is safe. It moves to the new shop\u2019s order, '
                    'and any difference is shown before you confirm. '
                    'Cancel any time for a full refund.'
                : 'Nothing has been charged. You pay the new shop\u2019s price at delivery. '
                    'Cancel any time.',
            bodyColor: AppColors.greenText,
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _red,
              side: BorderSide(color: _red.withOpacity(0.25)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            onPressed: () => _cancel(context, model),
            icon: const Icon(Icons.close_rounded, size: 20),
            label: Text(o.isPaid ? 'Cancel & get full refund' : 'Cancel order'),
          ),
        ),
      ),
    );
  }
}

/// Tinted card: white icon square on the left, optional bold title, body text.
class _IconCard extends StatelessWidget {
  const _IconCard({
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.body,
    this.title,
    this.bodyColor = AppColors.muted,
  });
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String? title;
  final String body;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (title != null) ...[
              Text(title!,
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
              const SizedBox(height: 4),
            ],
            Text(body,
                style:
                    TextStyle(fontSize: 11.5, height: 1.45, color: bodyColor)),
          ]),
        ),
      ]),
    );
  }
}

/// Navy card: "Auto-assign a shop for me" + Assign.
class _AutoAssignCard extends StatelessWidget {
  const _AutoAssignCard({required this.onAssign});
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.auto_awesome_rounded,
              size: 20, color: AppColors.saffron),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Auto-assign a shop for me',
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white)),
            SizedBox(height: 2),
            Text('Best rated nearby shop with the same items',
                style: TextStyle(fontSize: 10.5, color: Colors.white70)),
          ]),
        ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.saffron,
            foregroundColor: AppColors.ink,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.5,
                fontWeight: FontWeight.w600),
          ),
          onPressed: onAssign,
          child: const Text('Assign'),
        ),
      ]),
    );
  }
}

/// One suggested shop: logo, name (+ Best match), rating · km · days, price, Send request.
class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.option,
    required this.best,
    required this.pieces,
    required this.delivery,
    required this.onSend,
  });
  final ShopOption option;
  final bool best;
  final int pieces;
  final String delivery;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final shop = option.shop;
    final buttonStyle =
        (best ? FilledButton.styleFrom : OutlinedButton.styleFrom)(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
          fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600),
    );
    const sendIcon = Icon(Icons.send_rounded, size: 16);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.saffronTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_rounded,
                size: 26, color: AppColors.navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
                if (best) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.saffronTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.auto_awesome_rounded,
                          size: 11, color: AppColors.saffronDk),
                      SizedBox(width: 3),
                      Text('Best match',
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.saffronDk)),
                    ]),
                  ),
                ],
              ]),
              const SizedBox(height: 5),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.saffronTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.star_rounded,
                        size: 12, color: AppColors.saffron),
                    const SizedBox(width: 2),
                    Text(shop.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 10.5, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                      '${shop.ratingCount} ratings \u00B7 ${shop.distanceKm} km \u00B7 $delivery',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10.5, color: AppColors.muted)),
                ),
              ]),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Same $pieces item${pieces == 1 ? '' : 's'}',
                  style:
                      const TextStyle(fontSize: 10.5, color: AppColors.muted)),
              Text(rupees(option.total),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
          ),
          if (best)
            FilledButton.icon(
              style: buttonStyle.copyWith(
                backgroundColor: const WidgetStatePropertyAll(AppColors.navy),
                foregroundColor: const WidgetStatePropertyAll(AppColors.white),
                iconColor: const WidgetStatePropertyAll(AppColors.saffron),
              ),
              onPressed: onSend,
              icon: sendIcon,
              label: const Text('Send request'),
            )
          else
            OutlinedButton.icon(
              style: buttonStyle.copyWith(
                foregroundColor: const WidgetStatePropertyAll(AppColors.navy),
                side: const WidgetStatePropertyAll(
                    BorderSide(color: AppColors.navy, width: 1.5)),
              ),
              onPressed: onSend,
              icon: sendIcon,
              label: const Text('Send request'),
            ),
        ]),
      ]),
    );
  }
}

/// "New total ₹540 · pay ₹30 more" before moving a paid order.
class _PriceChangeDialog extends StatelessWidget {
  const _PriceChangeDialog({required this.model, required this.option});
  final ChooseShopViewModel model;
  final ShopOption option;

  @override
  Widget build(BuildContext context) {
    final diff = model.difference(option);
    Widget row(String a, String b, {Color? color, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Text(a,
                style: TextStyle(
                    color: bold ? AppColors.ink : AppColors.muted,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
            const Spacer(),
            Text(b,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                    color: color)),
          ]),
        );
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Send to ${option.shop.name}?'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        row('You paid', rupees(model.order.total)),
        row('New total', rupees(option.total)),
        const Divider(height: 16),
        diff > 0
            ? row('Pay at pickup', rupees(diff), bold: true)
            : row('Refund to you', rupees(-diff),
                bold: true, color: AppColors.greenText),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send request')),
      ],
    );
  }
}
