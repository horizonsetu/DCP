import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:stacked/stacked.dart';

import 'login_viewmodel.dart';

enum Role { customer, shopPartner }

/// One app, two roles chosen at login. This starter builds the Customer side only.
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
                  const SizedBox(height: 16),
                  Center(
                      child: Image.asset('assets/illustrations/login_hero.png',
                          height: 200)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dry cleaning, picked up\nfrom your doorstep',
                      style: t.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                      'Choose a trusted shop near you. We pick up, they clean, we deliver back.',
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
