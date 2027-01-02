import 'dart:io';

import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

import 'profile_viewmodel.dart';

/// Profile tab (shown inside HomeShellView).
/// Every row opens its own page on top of the tabs (no bottom bar there).
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static const _red = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProfileViewModel>.reactive(
      viewModelBuilder: () => ProfileViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, ProfileViewModel model) {
    // TODO: open the real pages / links when they are ready.
    void soon(String what) => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what page goes here.')));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: RefreshIndicator(
        onRefresh: model.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _Header(model: model),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _section('ACCOUNT & PICKUP'),
                  _Group(children: [
                    _Row(
                      icon: Icons.receipt_long_outlined,
                      title: 'My orders',
                      subtitle: 'Track, rate or report an issue',
                      onTap: model.openMyOrders,
                    ),
                    _Row(
                      icon: Icons.location_on_outlined,
                      title: 'Saved addresses',
                      subtitle: model.addressesText,
                      onTap: model.openAddresses,
                    ),
                  ]),
                  _section('HELP & LEGAL'),
                  _Group(children: [
                    _Row(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Help & support',
                      subtitle:
                          '${AppConstants.SUPPORT_EMAIL} · ${AppConstants.SUPPORT_PHONE_TEXT}',
                      onTap: model.openHelp,
                    ),
                    _Row(
                      icon: Icons.shield_outlined,
                      title: 'Privacy policy',
                      onTap: () => soon('Privacy policy'),
                    ),
                    _Row(
                      icon: Icons.description_outlined,
                      title: 'Terms & conditions',
                      onTap: () => soon('Terms & conditions'),
                    ),
                    _Row(
                      icon: Icons.power_settings_new_rounded,
                      title: 'Log out',
                      showChevron: false,
                      onTap: () => model.logout(context),
                    ),
                    _Row(
                      icon: Icons.close_rounded,
                      title: 'Delete account',
                      subtitle: 'Remove your account and data',
                      titleColor: _red,
                      iconColor: _red,
                      onTap: () => model.deleteAccount(context),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  const SampleNote('DryClean Pe · by HorizonSetu Pvt Ltd'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 0, 10),
        child: Text(text,
            style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
      );
}

/// Navy header (name, phone, Edit) with the 3 stat cards overlapping its bottom.
class _Header extends StatelessWidget {
  const _Header({required this.model});
  final ProfileViewModel model;

  static const _statsOverlap = 44.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final path = model.photoPath;
    final url = model.avatarUrl;
    final letter = Text(model.initial,
        style: const TextStyle(
            color: AppColors.navy, fontSize: 24, fontWeight: FontWeight.w700));
    return Stack(children: [
      Container(
        margin: const EdgeInsets.only(bottom: _statsOverlap),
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
            padding: EdgeInsets.fromLTRB(20, top + 14, 16, 24 + _statsOverlap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Expanded(
                    child: Text('Profile',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ),
                  Material(
                    color: Colors.white.withOpacity(0.10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.white.withOpacity(0.25)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: model.openEditProfile,
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.edit_outlined,
                              size: 15, color: AppColors.saffron),
                          SizedBox(width: 6),
                          Text('Edit',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: model.openEditProfile,
                  child: Row(children: [
                    Container(
                      width: 76,
                      height: 76,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFB0835A), width: 2.5),
                      ),
                      alignment: Alignment.center,
                      child: path != null
                          ? Image.file(File(path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity)
                          : url != null
                              ? Image.network(url,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (_, __, ___) => letter)
                              : letter,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(model.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Row(children: [
                            const Icon(Icons.phone_outlined,
                                size: 14, color: AppColors.saffron),
                            const SizedBox(width: 6),
                            Text(
                                model.phone.isEmpty ? '' : '+91 ${model.phone}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ]),
                          const SizedBox(height: 2),
                          Text(
                              model.isLive
                                  ? 'Customer'
                                  : 'Customer · sample profile',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10.5)),
                        ],
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ]),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 0,
        child: Row(children: [
          _Stat(
              value: model.ordersDone,
              label: 'Orders done',
              onTap: model.openMyOrders),
          const SizedBox(width: 10),
          _Stat(
              value: model.addressCount,
              label: 'Saved addresses',
              onTap: model.openAddresses),
          const SizedBox(width: 10),
          _Stat(
              value: model.ratingsGiven,
              label: 'Ratings given',
              onTap: model.openMyOrders),
        ]),
      ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});
  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ShadowCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        onTap: onTap,
        child: Column(children: [
          Text('$value',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy)),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        ]),
      ),
    );
  }
}

/// White card holding rows with dividers between them.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: softShadow,
      ),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(),
            ),
          children[i],
        ],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.showChevron = true,
    this.titleColor = AppColors.ink,
    this.iconColor = AppColors.saffronDk,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool showChevron;
  final Color titleColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.saffronTint,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: titleColor)),
                  if (subtitle != null)
                    Text(subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10.5, color: AppColors.muted)),
                ],
              ),
            ),
            if (showChevron)
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.muted, size: 22),
          ]),
        ),
      ),
    );
  }
}
