import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'partner_state.dart';
import 'partner_widgets.dart';

/// PL4 · After OTP: "Ready to take orders?" with the shop available toggle.
class AvailabilityView extends StatelessWidget {
  const AvailabilityView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PartnerState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final on = state.available;
        return Scaffold(
          body: Column(children: [
            Container(
              color: AppColors.white,
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.paddingOf(context).top + 10, 16, 12),
              child: Row(children: [
                const ShopTile(),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('SHOP PARTNER',
                      style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.saffronDk)),
                  Text(state.shop.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ]),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  const Text('Ready to take orders?',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text(
                      'Turn this on when your shop is open and can clean clothes.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 16),
                  _ToggleCard(on: on, onChanged: state.setAvailable),
                  const SizedBox(height: 14),
                  const _RuleCard(
                    title: 'WHEN IT IS ON',
                    color: partnerGreen,
                    rows: [
                      (
                        Icons.notifications_none_rounded,
                        Color(0xFFE8F5E9),
                        partnerGreen,
                        'You get new requests',
                        'Customers near you can choose your shop and send dry-clean requests.'
                      ),
                      (
                        Icons.schedule_rounded,
                        AppColors.saffronTint,
                        AppColors.saffronDk,
                        'Reply in 5 minutes',
                        'Accept or decline each request. If you don\u2019t reply, the order goes to another shop.'
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _RuleCard(
                    title: 'WHEN IT IS OFF',
                    color: partnerRed,
                    rows: [
                      (
                        Icons.power_settings_new_rounded,
                        Color(0xFFFDECEC),
                        partnerRed,
                        'No new requests',
                        'Your shop is not shown for new orders. Turn it off when closed, busy or on leave.'
                      ),
                      (
                        Icons.check_rounded,
                        AppColors.navyTint,
                        AppColors.navy,
                        'Current orders continue',
                        'Orders you already accepted still need pickup, cleaning and delivery.'
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const SampleNote(
                      'You can change this any time from the top of the Orders screen.'),
                ],
              ),
            ),
          ]),
          bottomNavigationBar: PartnerBottomBar(
            child: FilledButton.icon(
              style: bigButton(),
              onPressed: () => Modular.to.navigate(AppRoutes.partnerHome),
              icon: const Icon(Icons.arrow_forward_rounded,
                  color: AppColors.saffron),
              label: const Text('Continue to orders'),
            ),
          ),
        );
      },
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(children: [
        const Positioned(
          right: -40,
          top: -40,
          child: SizedBox(
              width: 170,
              height: 170,
              child: CustomPaint(painter: WheelPainter())),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.storefront_outlined,
                    color: AppColors.saffron),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(on ? 'Shop is available' : 'Shop is unavailable',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      Text(
                          on
                              ? 'You are taking new orders'
                              : 'You are not taking new orders',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11)),
                    ]),
              ),
              Switch(
                value: on,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFF43A047),
              ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle,
                    size: 8,
                    color: on ? const Color(0xFF66BB6A) : Colors.white54),
                const SizedBox(width: 6),
                Text(
                    on
                        ? 'ON \u00B7 customers can send you requests'
                        : 'OFF \u00B7 no new requests',
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: on ? const Color(0xFFA5D6A7) : Colors.white70)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard(
      {required this.title, required this.color, required this.rows});
  final String title;
  final Color color;
  final List<(IconData, Color, Color, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: color)),
        for (final (icon, bg, fg, head, body) in rows)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(head,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(body,
                          style: const TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: AppColors.muted)),
                    ]),
              ),
            ]),
          ),
      ]),
    );
  }
}
