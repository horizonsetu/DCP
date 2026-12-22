import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

import 'partner_profile_viewmodel.dart';
import 'partner_widgets.dart';

/// P6 · Partner: profile (tab inside PartnerShellView).
class PartnerProfileView extends StatelessWidget {
  const PartnerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PartnerProfileViewModel>.reactive(
      viewModelBuilder: () => PartnerProfileViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, PartnerProfileViewModel model) {
    final s = model.state;
    void soon(String what) => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what page goes here.')));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(model: model),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ShadowCard(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                child: Row(children: [
                  _iconBox(Icons.storefront_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Shop is available',
                              style: TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w700)),
                          Text(
                              s.available
                                  ? 'Taking new orders'
                                  : 'Not taking new orders',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.muted)),
                        ]),
                  ),
                  Switch(
                    value: s.available,
                    onChanged: model.setAvailable,
                    activeColor: Colors.white,
                    activeTrackColor: partnerGreen,
                  ),
                ]),
              ),
              _section('SHOP & PAYOUTS'),
              _group([
                _Row(
                  icon: Icons.storefront_outlined,
                  title: 'Shop details',
                  subtitle: 'Owner, contact, address, GST',
                  onTap: model.openShopDetails,
                ),
                _Row(
                  icon: Icons.account_balance_outlined,
                  title: 'Bank account for payouts',
                  subtitle: s.bank,
                  onTap: () => soon('Bank account'),
                ),
              ]),
              _section('HELP & LEGAL'),
              _group([
                _Row(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Help & support',
                  subtitle:
                      '${AppConstants.SUPPORT_EMAIL} \u00B7 ${AppConstants.SUPPORT_PHONE_TEXT}',
                  onTap: model.openHelp,
                ),
                _Row(
                  icon: Icons.shield_outlined,
                  title: 'Terms & privacy',
                  onTap: () => soon('Terms & privacy'),
                ),
                _Row(
                  icon: Icons.power_settings_new_rounded,
                  title: 'Log out',
                  showChevron: false,
                  onTap: () => model.logout(context),
                ),
              ]),
              const SizedBox(height: 16),
              const SampleNote('DryClean Pe \u00B7 by HorizonSetu Pvt Ltd'),
            ]),
          ),
        ],
      ),
    );
  }

  static Widget _iconBox(IconData icon) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: AppColors.saffronTint,
            borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: AppColors.saffronDk),
      );

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 0, 10),
        child: Text(text,
            style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
      );

  Widget _group(List<Widget> rows) => ShadowCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) const Divider(indent: 66, endIndent: 16),
          ],
        ]),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.model});
  final PartnerProfileViewModel model;

  static const _overlap = 44.0;

  @override
  Widget build(BuildContext context) {
    final s = model.state;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(children: [
      Container(
        margin: const EdgeInsets.only(bottom: _overlap),
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Stack(children: [
          Positioned(
            right: -50,
            top: top - 40,
            child: const SizedBox(
                width: 200,
                height: 200,
                child: CustomPaint(painter: WheelPainter())),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 14, 16, 24 + _overlap),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Profile',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              Row(children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.saffronTint,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Icon(Icons.storefront_rounded,
                      size: 38, color: AppColors.navy),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.shop.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700)),
                        Text('${s.ownerName} \u00B7 ${s.phoneText}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11.5)),
                        const Text('Shop partner \u00B7 sample profile',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 10.5)),
                      ]),
                ),
              ]),
            ]),
          ),
        ]),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 0,
        child: Row(children: [
          _stat(s.shop.rating.toStringAsFixed(1), 'Shop rating'),
          const SizedBox(width: 10),
          _stat('${s.ordersDone}', 'Orders done'),
          const SizedBox(width: 10),
          _stat(s.replyTime, 'Reply time'),
        ]),
      ),
    ]);
  }

  Widget _stat(String value, String label) => Expanded(
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: softShadow,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            Text(label,
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ]),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle = '',
    required this.onTap,
    this.showChevron = true,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(children: [
          PartnerProfileView._iconBox(icon),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600)),
              if (subtitle.isNotEmpty)
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10.5, color: AppColors.muted)),
            ]),
          ),
          if (showChevron)
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ]),
      ),
    );
  }
}
