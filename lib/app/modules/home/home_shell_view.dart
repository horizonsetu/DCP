import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:dryclean_pe_customer/app/modules/profile/my_orders_view.dart';
import 'package:dryclean_pe_customer/app/modules/profile/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'home_shell_viewmodel.dart';
import 'home_view.dart';

/// Bottom navigation: Home · Orders · Profile
class HomeShellView extends StatelessWidget {
  const HomeShellView({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeShellViewModel>.reactive(
      viewModelBuilder: () => HomeShellViewModel(initialTab),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, HomeShellViewModel model) {
    return Scaffold(
      body: IndexedStack(
        index: model.tab,
        children: const [
          HomeView(),
          MyOrdersView(inTabs: true),
          ProfileView(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: AppColors.navy, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              _NavItem(
                  icon: 'home',
                  label: 'Home',
                  on: model.tab == 0,
                  onTap: () => model.setTab(0)),
              _NavItem(
                  icon: 'orders',
                  label: 'Orders',
                  on: model.tab == 1,
                  onTap: () => model.setTab(1)),
              _NavItem(
                  icon: 'profile',
                  label: 'Profile',
                  on: model.tab == 2,
                  onTap: () => model.setTab(2)),
            ],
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
  final String icon;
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/icons/$icon.png',
                  width: 20, height: 20, color: Colors.white),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
