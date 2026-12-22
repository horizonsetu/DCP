import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'orders_board_view.dart';
import 'partner_profile_view.dart';
import 'partner_shell_viewmodel.dart';
import 'payouts_view.dart';

/// Shop partner home: Orders · Payouts · Profile.
class PartnerShellView extends StatelessWidget {
  const PartnerShellView({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PartnerShellViewModel>.reactive(
      viewModelBuilder: () => PartnerShellViewModel(initialTab),
      builder: (context, model, child) => Scaffold(
        body: IndexedStack(
          index: model.tab,
          children: const [
            OrdersBoardView(),
            PayoutsView(),
            PartnerProfileView(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: AppColors.navy, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              for (final (i, icon, label) in const [
                (0, Icons.list_alt_rounded, 'Orders'),
                (1, Icons.account_balance_wallet_outlined, 'Payouts'),
                (2, Icons.person_outline_rounded, 'Profile'),
              ])
                _NavItem(
                  icon: icon,
                  label: label,
                  on: model.tab == i,
                  onTap: () => model.setTab(i),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.on,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 48,
          decoration: BoxDecoration(
            color: on ? AppColors.saffron : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
          ]),
        ),
      ),
    );
  }
}
