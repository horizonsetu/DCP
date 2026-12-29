import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:stacked/stacked.dart';

import 'login_viewmodel.dart';

enum Role {
  customer('customer'),
  shopPartner('partner'); // TODO: confirm the partner value with backend

  /// `role` sent to the auth APIs.
  final String apiValue;
  const Role(this.apiValue);
}

/// One app, two roles chosen at login: Customer or Shop partner.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginViewModel>.reactive(
      viewModelBuilder: () => LoginViewModel(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Future<void> _getOtp(BuildContext context, LoginViewModel model) async {
    final message = await model.getOtp();
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _build(BuildContext context, LoginViewModel model) {
    final t = Theme.of(context).textTheme;
    final partner = model.role == Role.shopPartner;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Navy hero with logo + illustration
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.paddingOf(context).top + 16, 20, 24),
              decoration: const BoxDecoration(
                color: AppColors.navy,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/images/logo_full_white.png', height: 36),
                  if (partner)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text('SHOP PARTNER',
                          style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700,
                              color: AppColors.saffron)),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: partner
                          ? const _PartnerHero(key: ValueKey('partner'))
                          : Center(
                              key: const ValueKey('customer'),
                              child: Image.asset(
                                  'assets/illustrations/login_hero.png',
                                  height: 200)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      partner
                          ? 'Get dry-clean orders\nfor your shop'
                          : 'Dry cleaning, picked up\nfrom your doorstep',
                      style: t.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                      partner
                          ? 'Log in with your registered mobile number.'
                          : 'Choose a trusted shop near you. We pick up, they clean, we deliver back.',
                      style: t.bodySmall?.copyWith(fontSize: 11)),
                  const SizedBox(height: 20),
                  Text('Continue as',
                      style:
                          t.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _RoleSwitch(value: model.role, onChanged: model.setRole),
                  const SizedBox(height: 14),
                  TextField(
                    controller: model.phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => model.onPhoneChanged(),
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: 'Enter mobile number',
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 16, right: 8),
                        child: Text('+91',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      prefixIconConstraints:
                          BoxConstraints(minWidth: 0, minHeight: 0),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (partner) ...[
                    FilledButton.icon(
                      onPressed: model.isValid && !model.isBusy
                          ? () => _getOtp(context, model)
                          : null,
                      icon: const Icon(Icons.lock_outline_rounded,
                          size: 18, color: AppColors.saffron),
                      label: const Text('Log in with OTP'),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('New shop on DryClean Pe?',
                            style: t.bodySmall?.copyWith(fontSize: 10.5)),
                      ),
                      const Expanded(child: Divider()),
                    ]),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        minimumSize: const Size.fromHeight(50),
                        side:
                            const BorderSide(color: AppColors.navy, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600),
                      ),
                      onPressed: model.registerPartner,
                      icon: const Icon(Icons.storefront_outlined, size: 18),
                      label: const Text('Register as partner'),
                    ),
                  ] else
                    FilledButton(
                        onPressed: model.isValid && !model.isBusy
                            ? () => _getOtp(context, model)
                            : null,
                        child: const Text('Get OTP')),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                        'By continuing you agree to our Terms and Privacy Policy',
                        style: t.bodySmall?.copyWith(fontSize: 9)),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                      child: SampleTag(text: 'tip: enter any 10 digits')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Partner hero: storefront card with "New orders" and "Porter pickup & drop" chips.
class _PartnerHero extends StatelessWidget {
  const _PartnerHero({super.key});

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 8,
                  offset: Offset(0, 2)),
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: AppColors.saffronDk),
            const SizedBox(width: 5),
            Text(text,
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ]),
        );
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        left: 20,
        right: 20,
        top: 14,
        bottom: 14,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1E0),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: Image.asset('assets/illustrations/shop_storefront.png',
              fit: BoxFit.contain),
        ),
      ),
      Positioned(
          right: 0, top: 0, child: chip(Icons.list_alt_rounded, 'New orders')),
      Positioned(
          left: 0,
          bottom: 0,
          child: chip(Icons.local_shipping_outlined, 'Porter pickup & drop')),
    ]);
  }
}

class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.value, required this.onChanged});
  final Role value;
  final ValueChanged<Role> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(Role r, String label) {
      final on = r == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: on ? AppColors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(label,
                style: TextStyle(
                  fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                  color: on ? AppColors.ink : AppColors.muted,
                )),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: const Color(0xFFF1EADF),
          borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        seg(Role.customer, 'Customer'),
        seg(Role.shopPartner, 'Shop partner')
      ]),
    );
  }
}
