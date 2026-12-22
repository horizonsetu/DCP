import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'orders_board_viewmodel.dart';
import 'partner_state.dart';
import 'partner_widgets.dart';

/// P2 · Partner: order board (tab inside PartnerShellView).
class OrdersBoardView extends StatelessWidget {
  const OrdersBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OrdersBoardViewModel>.reactive(
      viewModelBuilder: () => OrdersBoardViewModel(),
      onViewModelReady: (model) =>
          model.init((m) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(m)))),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, OrdersBoardViewModel model) {
    final s = model.state;
    final request = model.request;
    final orders = model.orders;
    return Column(children: [
      const PartnerTopBar(title: 'Orders'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            if (request != null) ...[
              _RequestBanner(
                order: request,
                left: model.requestLeft(request),
                onTap: () => model.openRequest(request),
              ),
              const SizedBox(height: 12),
            ],
            // Stats
            PartnerCard(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: IntrinsicHeight(
                child: Row(children: [
                  _stat('${s.activeCount}', 'Active orders', AppColors.navy),
                  const VerticalDivider(width: 1),
                  _stat('${s.dueTodayCount}', 'Due today', AppColors.saffronDk),
                  const VerticalDivider(width: 1),
                  _stat(s.shop.rating.toStringAsFixed(1), 'Shop rating',
                      partnerGreen),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            // Stage tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(children: [
                for (final t in OrdersBoardViewModel.tabs)
                  _TabPill(
                    label: t.label,
                    count: model.countOf(t),
                    on: model.tab == t,
                    onTap: () => model.setTab(t),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            if (orders.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(children: [
                  Image.asset('assets/illustrations/empty_no_orders.png',
                      height: 120),
                  const SizedBox(height: 8),
                  Text(
                      'No orders ${model.tab == PartnerStage.done ? 'done yet' : model.tab.label.toLowerCase()}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, color: AppColors.muted)),
                ]),
              ),
            for (var i = 0; i < orders.length; i++) ...[
              _OrderCard(
                order: orders[i],
                primary: i == 0,
                model: model,
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    ]);
  }

  Widget _stat(String value, String label, Color color) => Expanded(
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        ]),
      );
}

class _RequestBanner extends StatelessWidget {
  const _RequestBanner(
      {required this.order, required this.left, required this.onTap});
  final PartnerOrder order;
  final Duration left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mm = left.inMinutes;
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.saffronDk,
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.notifications_active_outlined,
                  color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('New dry-clean request',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    Text.rich(TextSpan(
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11),
                      children: [
                        TextSpan(text: '#${order.id} \u00B7 respond in '),
                        TextSpan(
                            text: '$mm:$ss',
                            style: const TextStyle(
                                color: AppColors.saffron,
                                fontWeight: FontWeight.w700)),
                      ],
                    )),
                  ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill(
      {required this.label,
      required this.count,
      required this.on,
      required this.onTap});
  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: on ? AppColors.navy : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: on ? AppColors.navy : AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: on ? Colors.white : AppColors.ink)),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Text('$count',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: on ? AppColors.saffron : AppColors.muted)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(
      {required this.order, required this.primary, required this.model});
  final PartnerOrder order;
  final bool primary;
  final OrdersBoardViewModel model;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final (String line, Widget? action) = switch (o.stage) {
      PartnerStage.arriving => (
          'Porter arriving ${clockText(o.dropAt)} \u00B7 '
              '${o.express ? 'Express, by' : 'deliver by'} ${shortDate(o.deliverBy)}',
          _button(
            filled: primary,
            icon: Icons.verified_user_outlined,
            label: 'Verify intake OTP',
            onTap: () => model.verifyIntake(o),
          ),
        ),
      PartnerStage.atShop => (
          'Received \u00B7 deliver by ${shortDate(o.deliverBy)}',
          _button(
            filled: false,
            icon: Icons.check_circle_outline_rounded,
            label: 'Mark as ready',
            onTap: () => model.markReady(o),
          ),
        ),
      PartnerStage.ready => switch (o.riderStatus) {
          RiderStatus.searching => (
              'Finding a Porter rider \u00B7 waiting ${model.waitedText(o)}',
              _button(
                  filled: false,
                  icon: Icons.radar_rounded,
                  label: 'View rider request',
                  onTap: () => model.openPorter(o)),
            ),
          RiderStatus.coming => (
              '${o.rider?.name ?? 'Rider'} \u00B7 reaching in ${model.state.riderEta(o)} min',
              Column(children: [
                _button(
                    filled: false,
                    icon: Icons.two_wheeler_rounded,
                    label: 'Rider is coming',
                    onTap: () => model.openPorter(o)),
                TextButton(
                    onPressed: () => model.demoDelivered(o),
                    child: const Text('Demo: mark delivered',
                        style: TextStyle(fontSize: 11))),
              ]),
            ),
          RiderStatus.noRider => (
              'No rider accepted \u00B7 deliver by ${shortDate(o.deliverBy)}',
              _button(
                  filled: true,
                  icon: Icons.sync_rounded,
                  label: 'Try again',
                  onTap: () => model.requestPorter(o)),
            ),
          RiderStatus.none => (
              'Cleaned \u00B7 deliver by ${shortDate(o.deliverBy)}',
              _button(
                filled: true,
                icon: Icons.local_shipping_outlined,
                label: 'Request Porter pickup',
                onTap: () => model.requestPorter(o),
              ),
            ),
        },
      PartnerStage.done => (
          'Delivered ${shortDate(o.deliveredOn ?? o.deliverBy)} \u00B7 bill ${rupees(o.bill)}',
          null,
        ),
      PartnerStage.request => ('', null),
    };

    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => o.stage == PartnerStage.arriving
            ? model.verifyIntake(o)
            : model.openOrder(o),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _Icons(order: o),
              const SizedBox(width: 10),
              Expanded(
                child: Text('#${o.id} \u00B7 ${o.count} items',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              _StatusChip(order: o),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.schedule_rounded,
                  size: 14, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(line,
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.muted)),
              ),
            ]),
            if (action != null) ...[const SizedBox(height: 12), action],
          ]),
        ),
      ),
    );
  }

  Widget _button({
    required bool filled,
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    const text = TextStyle(
        fontFamily: 'Poppins', fontSize: 13.5, fontWeight: FontWeight.w600);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return SizedBox(
      width: double.infinity,
      child: filled
          ? FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(46),
                  shape: shape,
                  textStyle: text),
              onPressed: onTap,
              icon: Icon(icon, size: 18, color: AppColors.saffron),
              label: Text(label),
            )
          : OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(46),
                  side: const BorderSide(color: AppColors.line, width: 1.5),
                  shape: shape,
                  textStyle: text),
              onPressed: onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
            ),
    );
  }
}

/// Up to 3 cloth icons side by side.
class _Icons extends StatelessWidget {
  const _Icons({required this.order});
  final PartnerOrder order;

  @override
  Widget build(BuildContext context) {
    final seen = <String>{};
    final icons = [
      for (final p in order.pieces)
        if (seen.add(p.item.iconAsset)) p.item.iconAsset
    ].take(3);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: AppColors.navyTint, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final a in icons)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Image.asset(a, width: 22, height: 22),
          ),
      ]),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.order});
  final PartnerOrder order;

  @override
  Widget build(BuildContext context) {
    final (
      String text,
      Color bg,
      Color fg,
      IconData? icon
    ) = order.express && order.stage != PartnerStage.done
        ? (
            'Express',
            AppColors.saffronTint,
            AppColors.saffronDk,
            Icons.bolt_rounded
          )
        : switch (order.stage) {
            PartnerStage.ready || PartnerStage.done => (
                order.stage.label,
                const Color(0xFFE8F5E9),
                partnerGreen,
                null
              ),
            _ => (order.stage.label, AppColors.navyTint, AppColors.navy, null),
          };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) Icon(icon, size: 12, color: fg),
        Text(text,
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}
