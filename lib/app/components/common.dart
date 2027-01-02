import 'package:flutter/material.dart';

import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';

String rupees(int amount) => '\u20B9$amount';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

/// "Mon, 14 Dec"
String shortDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
String dayName(DateTime d) => _days[d.weekday - 1];
String monthName(DateTime d) => _months[d.month - 1];

/// "1 minute", "15 minutes"
String minutesText(Duration d) =>
    '${d.inMinutes} minute${d.inMinutes == 1 ? '' : 's'}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Small "SAMPLE" tag. Put it next to any sample number or name.
class SampleTag extends StatelessWidget {
  const SampleTag({super.key, this.text = 'sample'});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      '($text)',
      style: const TextStyle(
          fontSize: 9, color: AppColors.muted, fontWeight: FontWeight.w400),
    );
  }
}

/// White rounded card used across screens.
class AppCard extends StatelessWidget {
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.color});
  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// Info strip (tinted box with an icon), e.g. "We only use your number to ..."
class InfoBox extends StatelessWidget {
  const InfoBox(
      {super.key,
      required this.text,
      this.icon = Icons.info_outline_rounded,
      this.tint = AppColors.navyTint,
      this.iconColor = AppColors.navy});
  final String text;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration:
          BoxDecoration(color: tint, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style:
                      const TextStyle(fontSize: 10.5, color: AppColors.ink))),
        ],
      ),
    );
  }
}

/// Cloth icon inside a tinted circle (64 dp circle, 48 dp icon) as in the designs.
/// [url]: picture from the API ("image"). [asset]: local picture (sample
/// data). Empty [asset] and no [url] (API "image": null): empty circle.
class ClothIcon extends StatelessWidget {
  const ClothIcon(this.asset,
      {super.key,
      this.url,
      this.size = 56,
      this.tint = AppColors.navyTint,
      this.selected = false});
  final String asset;
  final String? url;
  final double size;
  final Color tint;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint,
        shape: BoxShape.circle,
        border:
            selected ? Border.all(color: AppColors.saffron, width: 2.5) : null,
      ),
      alignment: Alignment.center,
      child: _image(),
    );
  }

  Widget _image() {
    final box = SizedBox.square(dimension: size * 0.62);
    final local = asset.isEmpty
        ? box
        : Image.asset(asset, width: size * 0.62, height: size * 0.62);
    final u = url;
    if (u == null || u.isEmpty) return local;
    return Image.network(u,
        width: size * 0.62,
        height: size * 0.62,
        fit: BoxFit.contain,
        loadingBuilder: (_, child, progress) => progress == null ? child : box,
        errorBuilder: (_, __, ___) => box);
  }
}

/// Line icon from assets/icons (24 dp PNG).
class AssetIcon extends StatelessWidget {
  const AssetIcon(this.name, {super.key, this.size = 20, this.color});
  final String name; // e.g. 'verified'
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset('assets/icons/$name.png',
      width: size, height: size, color: color);
}

/// Sticky bottom bar used for "N items · ₹X  [Choose pickup →]" and similar.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: child,
    );
  }
}

/// Navy pill: left = summary, right = action label with arrow.
class SummaryButton extends StatelessWidget {
  const SummaryButton(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.action,
      required this.onTap});
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? AppColors.muted : AppColors.navy,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 9.5)),
                  ],
                ),
              ),
              Text(action,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rating line: ★ 4.7  212 ratings
class RatingText extends StatelessWidget {
  const RatingText({super.key, required this.rating, required this.count});
  final double rating;
  final int count;

  @override
  Widget build(BuildContext context) {
    // No ratings yet (API rating null → 0): show nothing.
    if (count == 0 && rating == 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.saffron),
        const SizedBox(width: 2),
        Text(rating.toStringAsFixed(1),
            style:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 10.5)),
        const SizedBox(width: 6),
        Text('$count ratings',
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
      ],
    );
  }
}

/// − 2 + stepper
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.qty, required this.onChanged});
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (qty == 0) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 38),
          side: const BorderSide(color: AppColors.navy, width: 1.5),
        ),
        onPressed: () => onChanged(1),
        child: const Text('ADD', style: TextStyle(fontSize: 12)),
      );
    }
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_rounded,
                size: 18, color: AppColors.navy),
            onPressed: () => onChanged(qty - 1),
          ),
          Text('$qty', style: const TextStyle(fontWeight: FontWeight.w600)),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon:
                const Icon(Icons.add_rounded, size: 18, color: AppColors.navy),
            onPressed: () => onChanged(qty + 1),
          ),
        ],
      ),
    );
  }
}

/// Selectable card row with a round check on the left (used for delivery speed and payment).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile(
      {super.key,
      required this.selected,
      required this.title,
      this.subtitle,
      this.trailing,
      required this.onTap});
  final bool selected;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.saffronDk : AppColors.line,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Section title row.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(text, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
