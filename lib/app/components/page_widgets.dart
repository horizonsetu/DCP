import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';

/// Back button · title + subtitle · optional action on the right.
/// Used on screens opened from Profile (no bottom tabs there).
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.onBack,
    this.trailing,
  });
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackSquareButton(onTap: onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy)),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// White rounded square with a "<".
class BackSquareButton extends StatelessWidget {
  const BackSquareButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: softShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: const Icon(Icons.chevron_left_rounded,
              color: AppColors.ink, size: 24),
        ),
      ),
    );
  }
}

const softShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
];

/// White card with a soft shadow and no border (as in the profile designs).
class ShadowCard extends StatelessWidget {
  const ShadowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: softShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// "Full name *" / "Email (optional)"
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text,
      {super.key, this.required = false, this.optional = false});
  final String text;
  final bool required;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(TextSpan(
        style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.ink),
        children: [
          TextSpan(text: text),
          if (required)
            const TextSpan(
                text: ' *', style: TextStyle(color: Color(0xFFC62828))),
          if (optional)
            const TextSpan(
                text: ' (optional)',
                style: TextStyle(
                    fontWeight: FontWeight.w400, color: AppColors.muted)),
        ],
      )),
    );
  }
}

/// Small grey help text under a field.
class FieldHint extends StatelessWidget {
  const FieldHint(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6, left: 2),
        child: Text(text,
            style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
      );
}

/// Input style for the profile and address forms.
InputDecoration formInput({
  String? hint,
  IconData? icon,
  Widget? suffix,
  Color fill = AppColors.white,
}) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: fill,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    prefixIcon:
        icon == null ? null : Icon(icon, size: 18, color: AppColors.saffronDk),
    suffixIcon: suffix,
    border: border(AppColors.line),
    enabledBorder: border(AppColors.line),
    disabledBorder: border(AppColors.line),
    focusedBorder: border(AppColors.saffron, 1.5),
    errorBorder: border(const Color(0xFFC62828)),
    focusedErrorBorder: border(const Color(0xFFC62828), 1.5),
    errorStyle: const TextStyle(fontSize: 9.5),
  );
}

const formText = TextStyle(fontSize: 13, color: AppColors.ink);

/// Small tag such as "Default" or "✓ Verified".
class Tag extends StatelessWidget {
  const Tag(this.text,
      {super.key,
      this.icon,
      this.bg = AppColors.saffronTint,
      this.fg = AppColors.saffronDk});
  final String text;
  final IconData? icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
        ],
        Text(text,
            style: TextStyle(
                fontSize: 9.5, fontWeight: FontWeight.w600, color: fg)),
      ]),
    );
  }
}

/// Bottom bar with one navy button: "✓ Save changes".
class SaveBar extends StatelessWidget {
  const SaveBar({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, 14 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        icon: const Icon(Icons.check_rounded, color: AppColors.saffron),
        label: Text(label),
      ),
    );
  }
}

/// Drawn map preview with a pin in the middle (no map SDK yet).
/// TODO: swap for a real map when a maps package is added.
class MapPreview extends StatelessWidget {
  const MapPreview({super.key, this.height = 150, this.child});
  final double height;
  final Widget? child; // e.g. "Change on map" chip at the bottom

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _MapPainter())),
          Align(
            alignment: const Alignment(0, -0.25),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.location_on_rounded,
                  size: 46, color: AppColors.saffronDk),
              Transform.translate(
                offset: const Offset(0, -6),
                child: Container(
                  width: 18,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0x33000000),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ]),
          ),
          if (child != null)
            Positioned(
                left: 0, right: 0, bottom: 12, child: Center(child: child)),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFF2EEE6));

    final block = Paint()..color = const Color(0xFFE6DFD2);
    final park = Paint()..color = const Color(0xFFD9EED3);
    RRect r(double l, double t, double rw, double rh) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(l * w, t * h, rw * w, rh * h),
            const Radius.circular(8));
    canvas.drawRRect(r(0.08, 0.12, 0.30, 0.18), block);
    canvas.drawRRect(r(0.60, 0.62, 0.32, 0.20), block);
    canvas.drawRRect(r(0.06, 0.58, 0.26, 0.20), park);
    canvas.drawRRect(r(0.58, 0.12, 0.26, 0.22), park);

    // River
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.72, 0)
        ..quadraticBezierTo(w * 0.74, h * 0.55, w * 1.02, h * 0.80),
      Paint()
        ..color = const Color(0xFFBFD3F2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );

    // Roads
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14;
    canvas.drawLine(Offset(0, h * 0.45), Offset(w, h * 0.45), road);
    canvas.drawLine(Offset(0, h * 0.90), Offset(w, h * 0.90), road);
    canvas.drawLine(Offset(w * 0.44, 0), Offset(w * 0.44, h), road);
    canvas.drawLine(Offset(w * 0.52, 0), Offset(w * 0.52, h), road);
    canvas.drawLine(Offset(w * 0.02, h * 1.05), Offset(w * 0.40, 0), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Centered grey line such as "All details are sample."
class SampleNote extends StatelessWidget {
  const SampleNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.muted)),
      );
}

/// Faint wheel drawn on navy banners (Help, Profile header).
class WheelPainter extends CustomPainter {
  const WheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final p = Paint()
      ..color = Colors.white.withOpacity(0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(c, r * 0.28, p);
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi / 12;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * r * 0.28,
        c + Offset(math.cos(a), math.sin(a)) * r,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
