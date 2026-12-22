import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'partner_state.dart';

/// P7 · Partner: shop details (view only). Changes go through support.
class ShopDetailsView extends StatelessWidget {
  const ShopDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = PartnerState.instance;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader(
            title: 'Shop details',
            subtitle: 'View only \u00B7 sample details',
            onBack: () => Modular.to.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.navyTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 18, color: AppColors.navy),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                          'These details are locked. To change anything, request support: '
                          '${AppConstants.SUPPORT_EMAIL} \u00B7 ${AppConstants.SUPPORT_PHONE_TEXT}.',
                          style: TextStyle(fontSize: 11, height: 1.4)),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                _card(Icons.person_outline_rounded, 'Owner', [
                  _pair(_Locked('First name', s.ownerFirst),
                      _Locked('Last name', s.ownerLast)),
                  _Locked('Phone number', s.phoneText),
                  _Locked('Email', s.email),
                ]),
                _card(Icons.storefront_outlined, 'Shop', [
                  _pair(_Locked('Shop name', s.shop.name),
                      _Locked('GST number', s.gst)),
                ]),
                _card(Icons.location_on_outlined, 'Shop address', [
                  _Locked('Address line 1', s.address1),
                  _Locked('Address line 2', s.address2),
                  Row(children: [
                    Expanded(child: _Locked('City', s.city)),
                    const SizedBox(width: 8),
                    Expanded(child: _Locked('State', s.state)),
                    const SizedBox(width: 8),
                    Expanded(child: _Locked('Pincode', s.pincode)),
                  ]),
                ]),
                const SampleNote('All details are sample.'),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => Row(children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ]);

  Widget _card(IconData icon, String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShadowCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: AppColors.saffronDk),
              const SizedBox(width: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy)),
            ]),
            const SizedBox(height: 10),
            ...children,
          ]),
        ),
      );
}

/// Label + grey read-only box with a lock.
class _Locked extends StatelessWidget {
  const _Locked(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F3EC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(children: [
            Expanded(
              child: Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.lock_outline_rounded,
                size: 13, color: AppColors.muted),
          ]),
        ),
      ]),
    );
  }
}
