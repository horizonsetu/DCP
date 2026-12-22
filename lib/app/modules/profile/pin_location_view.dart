import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'pin_location_viewmodel.dart';

/// Pin location on map: "Set your pickup point". Full screen, no bottom tabs.
class PinLocationView extends StatelessWidget {
  const PinLocationView({super.key, this.args});
  final PinLocationArgs? args;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PinLocationViewModel>.reactive(
      viewModelBuilder: () => PinLocationViewModel(args),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, PinLocationViewModel model) {
    final results = model.results;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        // Map (drag to move)
        Positioned.fill(
          child: GestureDetector(
            onPanStart: (_) => model.dragStart(),
            onPanUpdate: (d) => model.drag(d.delta),
            onPanEnd: (_) => model.dragEnd(),
            child: CustomPaint(painter: _BigMapPainter(model.mapOffset)),
          ),
        ),
        // Pin in the middle of the map area
        Positioned.fill(
          bottom: 230,
          child: IgnorePointer(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: model.moving ? 0 : 1,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(10)),
                    child: const Text('Porter will come here',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedSlide(
                  duration: const Duration(milliseconds: 150),
                  offset: Offset(0, model.moving ? -0.25 : 0),
                  child: const Icon(Icons.location_on_rounded,
                      size: 52, color: AppColors.saffronDk),
                ),
                Transform.translate(
                  offset: const Offset(0, -8),
                  child: Container(
                    width: 20,
                    height: 7,
                    decoration: BoxDecoration(
                        color: const Color(0x33000000),
                        borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ]),
            ),
          ),
        ),
        // Header + search
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(children: [
              Row(children: [
                BackSquareButton(onTap: model.back),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: softShadow,
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Set your pickup point',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy)),
                        Text('Move the map to place the pin',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: softShadow,
                ),
                child: Column(children: [
                  TextField(
                    controller: model.searchController,
                    focusNode: model.searchFocus,
                    onChanged: model.searchChanged,
                    style: formText,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search area, street or landmark',
                      hintStyle: const TextStyle(
                          fontSize: 12.5, color: AppColors.muted),
                      prefixIcon: const Icon(Icons.search_rounded,
                          size: 20, color: AppColors.muted),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  if (model.query.isNotEmpty) ...[
                    const Divider(),
                    if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('No places found (sample list)',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                      ),
                    for (final p in results)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.location_on_outlined,
                            size: 18, color: AppColors.saffronDk),
                        title: Text(p.name,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        subtitle: Text(p.line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.muted)),
                        onTap: () => model.pick(p),
                      ),
                  ],
                ]),
              ),
            ]),
          ),
        ),
        // Bottom sheet
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 14),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: softShadow,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: model.useMyLocation,
                      child: const Icon(Icons.navigation_outlined,
                          color: AppColors.navy),
                    ),
                  ),
                ),
              ),
              _bottomSheet(context, model),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _bottomSheet(BuildContext context, PinLocationViewModel model) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 18, 16, 14 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.saffronTint,
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.location_on_outlined,
                size: 20, color: AppColors.saffronDk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(model.place.name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('${model.place.line} (sample)',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted, height: 1.4)),
              ],
            ),
          ),
          GestureDetector(
            onTap: model.focusSearch,
            child: const Text('Change',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.saffronDk,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.saffronDk)),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: AppColors.greenTint,
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.local_shipping_outlined,
                  size: 16, color: AppColors.greenText),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                  'Pickup and delivery are free inside our Delhi NCR service area.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.greenText)),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: model.moving ? null : model.confirm,
          icon: const Icon(Icons.check_rounded, color: AppColors.saffron),
          label: const Text('Confirm location'),
        ),
      ]),
    );
  }
}

/// Full-screen drawn map that repeats as it is dragged.
/// TODO: replace with a real map widget.
class _BigMapPainter extends CustomPainter {
  const _BigMapPainter(this.offset);
  final Offset offset;

  static const _tile = Size(360, 640);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFF0EBE2));
    final ox = offset.dx % _tile.width;
    final oy = offset.dy % _tile.height;
    for (var x = ox - _tile.width; x < size.width; x += _tile.width) {
      for (var y = oy - _tile.height; y < size.height; y += _tile.height) {
        canvas.save();
        canvas.translate(x, y);
        _drawTile(canvas);
        canvas.restore();
      }
    }
  }

  void _drawTile(Canvas canvas) {
    final w = _tile.width, h = _tile.height;
    final block = Paint()..color = const Color(0xFFE5DDD0);
    final park = Paint()..color = const Color(0xFFDCEED6);
    RRect r(double l, double t, double rw, double rh) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(l * w, t * h, rw * w, rh * h),
            const Radius.circular(10));
    canvas.drawRRect(r(0.08, 0.14, 0.40, 0.25), block);
    canvas.drawRRect(r(0.66, 0.12, 0.28, 0.32), park);
    canvas.drawRRect(r(0.06, 0.68, 0.30, 0.24), park);
    canvas.drawRRect(r(0.64, 0.66, 0.30, 0.26), block);

    // River
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.84, 0)
        ..cubicTo(w * 0.86, h * 0.5, w * 0.88, h * 0.75, w, h),
      Paint()
        ..color = const Color(0xFFBCD0F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    // Roads
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 16;
    canvas.drawLine(Offset(0, h * 0.52), Offset(w, h * 0.52), road);
    canvas.drawLine(Offset(w * 0.47, 0), Offset(w * 0.47, h), road);
    canvas.drawLine(Offset(w * 0.55, 0), Offset(w * 0.55, h), road);
    canvas.drawLine(Offset(w * 0.12, h), Offset(w * 0.40, 0), road);
  }

  @override
  bool shouldRepaint(covariant _BigMapPainter old) => old.offset != offset;
}
