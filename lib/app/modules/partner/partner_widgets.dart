import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'partner_state.dart';

const partnerRed = Color(0xFFC62828);
const partnerGreen = Color(0xFF2E7D32);

/// "Shirt 1", "Shirt 2" when an order has more than one of the same cloth.
String pieceTitle(PartnerOrder o, int index) {
  final p = o.pieces[index];
  final same = o.pieces.where((x) => x.item.id == p.item.id).toList();
  final name = p.item.name;
  return same.length > 1 ? '$name ${same.indexOf(p) + 1}' : name;
}

/// "3:30 pm"
String clockText(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'am' : 'pm'}';
}

/// Shop tile: storefront icon on a peach square.
class ShopTile extends StatelessWidget {
  const ShopTile({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.saffronTint,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(Icons.storefront_rounded,
          size: size * 0.58, color: AppColors.navy),
    );
  }
}

/// "SHOP PARTNER / Orders" header with the Online switch on the right.
class PartnerTopBar extends StatelessWidget {
  const PartnerTopBar(
      {super.key, required this.title, this.showOnline = true, this.onBack});
  final String title;
  final bool showOnline;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.paddingOf(context).top + 10, 12, 12),
      child: Row(children: [
        if (onBack != null) ...[
          IconButton(
            tooltip: 'Back',
            visualDensity: VisualDensity.compact,
            onPressed: onBack,
            icon: const Icon(Icons.chevron_left_rounded,
                size: 26, color: AppColors.ink),
          ),
          const SizedBox(width: 2),
        ],
        const ShopTile(),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('SHOP PARTNER',
                style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.saffronDk)),
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink)),
          ]),
        ),
        if (showOnline) const OnlineSwitch(),
      ]),
    );
  }
}

/// Green "Online ●" pill bound to [PartnerState.available].
class OnlineSwitch extends StatelessWidget {
  const OnlineSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PartnerState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final on = state.available;
        return Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFE8F5E9) : const Color(0xFFF1EADF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(on ? 'Online' : 'Offline',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: on ? partnerGreen : AppColors.muted)),
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: on,
                activeColor: Colors.white,
                activeTrackColor: partnerGreen,
                onChanged: (v) {
                  state.setAvailable(v);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                        content: Text(v
                            ? 'You are online. Customers can send you requests.'
                            : 'You are offline. No new requests until you turn this on.')));
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}

/// Small rounded chip: "Cotton", "No work", "Stain" (warn = saffron).
class InfoChip extends StatelessWidget {
  const InfoChip(this.text, {super.key, this.warn = false});
  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warn ? AppColors.saffronTint : AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: warn ? AppColors.saffron.withOpacity(0.4) : AppColors.line),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: warn ? AppColors.saffronDk : AppColors.navy)),
    );
  }
}

/// Stand-in for a cloth photo (no real photos in sample mode): tinted square
/// with a soft blot. TODO: show the uploaded photo URL from the API.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.seed,
    this.size = 44,
    this.height,
    this.label,
    this.stain = false,
    this.onTap,
  });
  final int seed;
  final double size; // width (and height unless [height] is given)
  final double? height;
  final String? label;
  final bool stain;
  final VoidCallback? onTap;

  static const _tints = [
    Color(0xFFDCE3F7),
    Color(0xFFEDE3D3),
    Color(0xFFD9DEF5),
    Color(0xFFF7D9E0),
  ];

  @override
  Widget build(BuildContext context) {
    final tint = stain ? const Color(0xFFF7D3DC) : _tints[seed % _tints.length];
    final h = height ?? size;
    final small = size < h ? size : h;
    final box = Container(
      width: size,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(small > 80 ? 20 : small * 0.25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, Color.lerp(tint, Colors.white, 0.5)!],
        ),
      ),
      child: Stack(children: [
        if (stain)
          Center(
            child: Container(
              width: small * 0.32,
              height: small * 0.32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFB07A6A).withOpacity(0.7),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFFB07A6A).withOpacity(0.6),
                      blurRadius: small * 0.15)
                ],
              ),
            ),
          ),
        Positioned(
          right: small > 80 ? 10 : small * 0.08,
          bottom: small > 80 ? 10 : small * 0.08,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Icon(Icons.photo_camera_outlined,
                size: small > 80 ? 16 : 10, color: AppColors.ink),
          ),
        ),
      ]),
    );
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        box,
        if (label != null) ...[
          const SizedBox(height: 3),
          Text(label!,
              style: const TextStyle(fontSize: 9, color: AppColors.muted)),
        ],
      ]),
    );
  }
}

/// One cloth: icon · "Suit (2-piece) · ₹320" · tag · chips · note · [trailing].
class ClothLine extends StatelessWidget {
  const ClothLine({
    super.key,
    required this.order,
    required this.index,
    this.trailing,
    this.onTap,
  });
  final PartnerOrder order;
  final int index;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = order.pieces[index];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClothIcon(p.item.iconAsset, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: pieceTitle(order, index),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                TextSpan(
                    text: '  \u00B7 ${rupees(p.item.pricePerPiece)}',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.muted)),
              ])),
              Text(p.tag,
                  style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted)),
              const SizedBox(height: 6),
              Wrap(spacing: 5, runSpacing: 5, children: [
                InfoChip(p.fabricText),
                InfoChip(p.workText),
                InfoChip(p.issuesText, warn: p.hasIssue),
              ]),
              if (p.details.note.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.outlined_flag_rounded,
                      size: 13, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('\u201C${p.details.note}\u201D',
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontStyle: FontStyle.italic,
                            color: AppColors.ink)),
                  ),
                ]),
              ],
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ]),
      ),
    );
  }
}

/// White card with a soft line, used across partner screens.
class PartnerCard extends StatelessWidget {
  const PartnerCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// Wide bottom button bar (white, top shadow).
class PartnerBottomBar extends StatelessWidget {
  const PartnerBottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: child,
    );
  }
}

ButtonStyle bigButton({Color bg = AppColors.navy, Color fg = Colors.white}) =>
    FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
          fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600),
    );
