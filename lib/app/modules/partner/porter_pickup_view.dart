import 'dart:math' as math;

import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';
import 'partner_widgets.dart';
import 'porter_pickup_viewmodel.dart';

/// Porter pickup after "Request Porter pickup":
/// Rider requested (waiting) → Rider is coming, or No rider yet.
class PorterPickupView extends StatelessWidget {
  const PorterPickupView({super.key, required this.order});
  final PartnerOrder order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PorterPickupViewModel>.reactive(
      viewModelBuilder: () => PorterPickupViewModel(order),
      onViewModelReady: (model) {
        // An old toast from the board would cover this screen's buttons.
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        model.init();
      },
      builder: (context, model, child) => _build(context, model),
    );
  }

  void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _call(BuildContext context, Future<bool> Function() call,
      String fallback) async {
    final ok = await call();
    if (!ok && context.mounted) _toast(context, fallback);
  }

  Future<void> _confirmCancel(
      BuildContext context, PorterPickupViewModel model) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel rider request?'),
        content: const Text(
            'The order stays Ready. You can request a Porter pickup again later.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep it')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: partnerRed),
            child: const Text('Cancel request'),
          ),
        ],
      ),
    );
    if (yes == true) model.cancelRequest();
  }

  Widget _build(BuildContext context, PorterPickupViewModel model) {
    final o = model.order;
    final status = model.status;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: model.title,
            subtitle: 'Order #${o.id} \u00B7 ${o.count} items',
            onBack: model.backToOrders,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                ShadowCard(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
                  child: Column(children: [
                    SizedBox(
                      height: status == RiderStatus.noRider ? 150 : 220,
                      child: switch (status) {
                        RiderStatus.coming => _RouteMap(eta: model.etaMinutes),
                        RiderStatus.noRider => const _NoRiderMap(),
                        _ => _RadarMap(waited: model.waitedText),
                      },
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(children: [
                        Text(
                            switch (status) {
                              RiderStatus.coming =>
                                '${model.rider!.name.split(' ').first} accepted your request',
                              RiderStatus.noRider =>
                                'No rider accepted this time',
                              _ => 'Waiting for a rider to accept',
                            },
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink)),
                        const SizedBox(height: 4),
                        Text(
                            switch (status) {
                              RiderStatus.coming =>
                                'Keep the clothes packed and ready to hand over.',
                              RiderStatus.noRider =>
                                'Riders near you are busy. Your order is safe and still marked Ready.',
                              _ =>
                                'We are asking riders near your shop. It usually takes 2\u20133 minutes.',
                            },
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12,
                                height: 1.45,
                                color: AppColors.muted)),
                      ]),
                    ),
                    if (status != RiderStatus.noRider) ...[
                      const SizedBox(height: 16),
                      _Steps(current: model.step),
                    ],
                  ]),
                ),
                const SizedBox(height: 12),
                if (status == RiderStatus.coming && model.rider != null) ...[
                  _RiderCard(rider: model.rider!),
                  const SizedBox(height: 12),
                ],
                _OrderCard(order: o, showDrop: status == RiderStatus.searching),
                const SizedBox(height: 12),
                if (status == RiderStatus.searching)
                  const _InfoRow(
                    icon: Icons.notifications_none_rounded,
                    iconBg: AppColors.saffronTint,
                    iconFg: AppColors.saffronDk,
                    title: 'You can go back to your work',
                    subtitle: 'We\u2019ll notify you when a rider accepts.',
                  ),
                if (status == RiderStatus.noRider)
                  ShadowCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      _InfoRow(
                        flat: true,
                        icon: Icons.sync_rounded,
                        iconBg: AppColors.navyTint,
                        iconFg: AppColors.navy,
                        title: 'Try again',
                        subtitle: 'We ask all riders near your shop again.',
                        onTap: model.tryAgain,
                      ),
                      const Divider(indent: 14, endIndent: 14),
                      _InfoRow(
                        flat: true,
                        icon: Icons.call_outlined,
                        iconBg: const Color(0xFFE8F5E9),
                        iconFg: partnerGreen,
                        title: 'Need it picked up soon?',
                        subtitle:
                            'Call support: ${AppConstants.SUPPORT_PHONE_TEXT}',
                        onTap: () => _call(context, model.callSupport,
                            'Call support on ${AppConstants.SUPPORT_PHONE_TEXT}'),
                      ),
                    ]),
                  ),
                if (AppConfig.useSampleData &&
                    status == RiderStatus.searching) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                          onPressed: model.demoAccept,
                          child: const Text('Demo: rider accepts',
                              style: TextStyle(fontSize: 11))),
                      TextButton(
                          onPressed: model.demoNoRider,
                          child: const Text('Demo: no rider',
                              style: TextStyle(fontSize: 11))),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ]),
      ),
      bottomNavigationBar: PartnerBottomBar(
        child: Row(children: [
          Expanded(
            child: switch (status) {
              RiderStatus.searching => _OutlineButton(
                  icon: Icons.close_rounded,
                  label: 'Cancel request',
                  color: partnerRed,
                  onTap: () => _confirmCancel(context, model),
                ),
              RiderStatus.coming => _OutlineButton(
                  icon: Icons.call_outlined,
                  label: 'Call rider',
                  onTap: () => _call(context, model.callRider,
                      'Could not start a call to the rider.'),
                ),
              _ => _OutlineButton(
                  icon: Icons.call_outlined,
                  label: 'Call support',
                  onTap: () => _call(context, model.callSupport,
                      'Call support on ${AppConstants.SUPPORT_PHONE_TEXT}'),
                ),
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: status == RiderStatus.noRider
                ? FilledButton.icon(
                    style: bigButton(),
                    onPressed: model.tryAgain,
                    icon: const Icon(Icons.sync_rounded,
                        color: AppColors.saffron, size: 20),
                    label: const Text('Try again'),
                  )
                : FilledButton.icon(
                    style: bigButton(),
                    onPressed: model.backToOrders,
                    icon: const Icon(Icons.format_list_bulleted_rounded,
                        color: AppColors.saffron, size: 20),
                    label: const Text('Back to orders'),
                  ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- buttons

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.ink,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: BorderSide(
            color: color == AppColors.ink
                ? AppColors.line
                : color.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600),
      ),
      icon: Icon(icon, size: 18),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}

// ---------------------------------------------------------------- cards

class _Steps extends StatelessWidget {
  const _Steps({required this.current});

  /// 0-based index of the step in progress; earlier steps are done.
  final int current;

  static const _labels = ['Request sent', 'Rider accepts', 'Picks up clothes'];

  @override
  Widget build(BuildContext context) {
    Widget dot(int i) {
      if (i < current) {
        return Container(
          width: 26,
          height: 26,
          decoration:
              const BoxDecoration(color: partnerGreen, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
        );
      }
      final now = i == current;
      return Container(
        width: 30,
        height: 30,
        padding: EdgeInsets.all(now ? 3 : 0),
        decoration: BoxDecoration(
          color: now ? AppColors.saffronTint : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: now ? AppColors.navy : AppColors.white,
            shape: BoxShape.circle,
            border: now ? null : Border.all(color: AppColors.line, width: 1.5),
          ),
          child: Text('${i + 1}',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: now ? Colors.white : AppColors.muted)),
        ),
      );
    }

    return Column(children: [
      SizedBox(
        height: 30,
        child: Row(children: [
          for (var i = 0; i < 3; i++) ...[
            Expanded(
              child: Row(children: [
                Expanded(
                  child: i == 0
                      ? const SizedBox()
                      : Container(
                          height: 2,
                          color: i <= current ? partnerGreen : AppColors.line),
                ),
                dot(i),
                Expanded(
                  child: i == 2
                      ? const SizedBox()
                      : Container(
                          height: 2,
                          color: i < current ? partnerGreen : AppColors.line),
                ),
              ]),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 6),
      Row(children: [
        for (var i = 0; i < 3; i++)
          Expanded(
            child: Text(_labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: i <= current ? FontWeight.w600 : FontWeight.w500,
                  color: i < current
                      ? partnerGreen
                      : i == current
                          ? AppColors.ink
                          : AppColors.muted,
                )),
          ),
      ]),
    ]);
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.showDrop});
  final PartnerOrder order;
  final bool showDrop;

  @override
  Widget build(BuildContext context) {
    final seen = <String>{};
    final icons = [
      for (final p in order.pieces)
        if (seen.add(p.item.iconAsset)) p.item.iconAsset
    ].take(2);
    return ShadowCard(
      child: Column(children: [
        Row(children: [
          for (final a in icons)
            Container(
              width: 38,
              height: 38,
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                  color: AppColors.navyTint,
                  borderRadius: BorderRadius.circular(10)),
              child: Image.asset(a),
            ),
          const SizedBox(width: 4),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('#${order.id} \u00B7 ${order.count} items',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              Text('Deliver by ${shortDate(order.deliverBy)}',
                  style:
                      const TextStyle(fontSize: 11.5, color: AppColors.muted)),
            ]),
          ),
          const Tag('Ready', bg: Color(0xFFE8F5E9), fg: partnerGreen),
        ]),
        if (showDrop) ...[
          const Divider(height: 24),
          Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: AppColors.navyTint,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.location_on_outlined,
                  size: 20, color: AppColors.navy),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Drop: ${order.customer}, ${order.area}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    Text('${order.distanceKm} km from your shop',
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.muted)),
                  ]),
            ),
          ]),
        ],
      ]),
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({required this.rider});
  final PorterRider rider;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      child: Column(children: [
        Row(children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: AppColors.navy, shape: BoxShape.circle),
            child: Text(rider.initials,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rider.name,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              Text('Rider \u00B7 ${rider.trips} trips',
                  style:
                      const TextStyle(fontSize: 11.5, color: AppColors.muted)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.star_border_rounded,
                  size: 14, color: partnerGreen),
              const SizedBox(width: 3),
              Text(rider.rating.toStringAsFixed(1),
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: partnerGreen)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.cream, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Expanded(
              child: Text('Bike number',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            Text(rider.bike,
                style: const TextStyle(
                    fontSize: 14,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.flat = false,
  });
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Inside another card (no own card).
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final row = Row(children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: iconBg, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: iconFg),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          Text(subtitle,
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ]),
      ),
    ]);
    if (!flat) return ShadowCard(child: row);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(padding: const EdgeInsets.all(14), child: row),
    );
  }
}

// ---------------------------------------------------------------- maps

/// Street-map look: blocks with grey / green patches and light roads.
class _MapPainter extends CustomPainter {
  const _MapPainter();

  static const _cols = [(0.0, 0.33), (0.37, 0.63), (0.67, 1.0)];
  static const _rows = [(0.0, 0.46), (0.52, 1.0)];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)),
        Paint()..color = const Color(0xFFFAF6F0));
    final block = Paint()..color = const Color(0xFFE9EDF4);
    final grey = Paint()..color = const Color(0xFFDDE2EB);
    final green = Paint()..color = const Color(0xFFD6EFD5);
    for (var r = 0; r < _rows.length; r++) {
      for (var c = 0; c < _cols.length; c++) {
        final rect = Rect.fromLTRB(
            _cols[c].$1 * w, _rows[r].$1 * h, _cols[c].$2 * w, _rows[r].$2 * h);
        final radius =
            Radius.circular((r == 0 && c != 1) || (r == 1 && c != 1) ? 18 : 0);
        canvas.drawRRect(
            RRect.fromRectAndCorners(
              rect,
              topLeft: r == 0 && c == 0 ? radius : Radius.zero,
              topRight: r == 0 && c == 2 ? radius : Radius.zero,
              bottomLeft: r == 1 && c == 0 ? radius : Radius.zero,
              bottomRight: r == 1 && c == 2 ? radius : Radius.zero,
            ),
            block);
        final patch = switch ((r, c)) {
          (0, 0) => grey,
          (0, 2) => green,
          (1, 0) => green,
          (1, 2) => grey,
          _ => null,
        };
        if (patch != null) {
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  rect.deflate(math.min(rect.width, rect.height) * 0.16),
                  const Radius.circular(12)),
              patch);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShopPin extends StatelessWidget {
  const _ShopPin({this.size = 58});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.navy,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Icon(Icons.storefront_rounded,
          size: size * 0.48, color: AppColors.saffron),
    );
  }
}

class _BikePin extends StatelessWidget {
  const _BikePin({this.filled = false, this.grey = false, this.size = 38});
  final bool filled;
  final bool grey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = grey ? AppColors.muted : AppColors.saffronDk;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? AppColors.saffronDk : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
            color: filled
                ? Colors.white
                : grey
                    ? AppColors.line
                    : AppColors.saffronDk,
            width: filled ? 3 : 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Icon(Icons.two_wheeler_rounded,
          size: size * 0.5, color: filled ? Colors.white : color),
    );
  }
}

class _MapChip extends StatelessWidget {
  const _MapChip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: softShadow,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.schedule_rounded,
            size: 14, color: AppColors.saffronDk),
        const SizedBox(width: 6),
        Text(text,
            style:
                const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Waiting: rings around the shop with nearby riders.
class _RadarMap extends StatelessWidget {
  const _RadarMap({required this.waited});
  final String waited;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final center = Offset(w / 2, h / 2);
      final radii = [h * 0.22, h * 0.36, h * 0.5];
      Offset on(double r, double deg) =>
          center +
          Offset(math.cos(deg * math.pi / 180), math.sin(deg * math.pi / 180)) *
              r;
      final bikes = [on(radii[2], 205), on(radii[2], -10), on(radii[1], 60)];
      return Stack(clipBehavior: Clip.none, children: [
        const Positioned.fill(child: CustomPaint(painter: _MapPainter())),
        Positioned.fill(
          child: CustomPaint(painter: _RingsPainter(center, radii)),
        ),
        Positioned(
          left: center.dx - 29,
          top: center.dy - 29,
          child: const _ShopPin(),
        ),
        for (final b in bikes)
          Positioned(left: b.dx - 19, top: b.dy - 19, child: const _BikePin()),
        Positioned(top: 10, right: 10, child: _MapChip('Waiting $waited')),
      ]);
    });
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.center, this.radii);
  final Offset center;
  final List<double> radii;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = radii.length - 1; i >= 0; i--) {
      canvas.drawCircle(
          center,
          radii[i],
          Paint()
            ..color = AppColors.saffron.withOpacity(0.06 + (2 - i) * 0.03));
      canvas.drawCircle(
          center,
          radii[i],
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = AppColors.saffronDk.withOpacity(0.35 + (2 - i) * 0.15));
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) =>
      old.center != center || old.radii != radii;
}

/// Rider coming: route from the rider to the shop.
class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.eta});
  final int eta;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final rider = Offset(w * 0.15, h * 0.22);
      final shop = Offset(w * 0.65, h * 0.64);
      return Stack(clipBehavior: Clip.none, children: [
        const Positioned.fill(child: CustomPaint(painter: _MapPainter())),
        Positioned.fill(
          child: CustomPaint(
            painter: _RoutePainter([
              rider,
              Offset(w * 0.35, rider.dy),
              Offset(w * 0.35, h * 0.49),
              Offset(shop.dx, h * 0.49),
              shop,
            ]),
          ),
        ),
        Positioned(
            left: shop.dx - 29, top: shop.dy - 29, child: const _ShopPin()),
        Positioned(
          left: rider.dx - 21,
          top: rider.dy - 21,
          child: const _BikePin(filled: true, size: 42),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: _MapChip('Reaching in $eta min'),
        ),
      ]);
    });
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.points);
  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = AppColors.saffronDk);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.points != points;
}

/// No rider: dashed rings, riders greyed out.
class _NoRiderMap extends StatelessWidget {
  const _NoRiderMap();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final center = Offset(w / 2, h / 2);
      final bikes = [
        center + Offset(-w * 0.3, -h * 0.22),
        center + Offset(w * 0.32, -h * 0.15),
        center + Offset(w * 0.22, h * 0.3),
      ];
      return Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.saffronTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: CustomPaint(
                painter: _DashedRingsPainter(center, [h * 0.36, h * 0.62])),
          ),
        ),
        Positioned(
            left: center.dx - 26,
            top: center.dy - 26,
            child: const _ShopPin(size: 52)),
        for (final b in bikes)
          Positioned(
              left: b.dx - 17,
              top: b.dy - 17,
              child: const _BikePin(grey: true, size: 34)),
      ]);
    });
  }
}

class _DashedRingsPainter extends CustomPainter {
  _DashedRingsPainter(this.center, this.radii);
  final Offset center;
  final List<double> radii;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.saffronDk.withOpacity(0.35);
    for (final r in radii) {
      final dashes = (2 * math.pi * r / 10).floor();
      final step = 2 * math.pi / dashes;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(Rect.fromCircle(center: center, radius: r), i * step,
            step * 0.55, false, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DashedRingsPainter old) => old.center != center;
}
