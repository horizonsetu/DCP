import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

import 'partner_widgets.dart';
import 'register_viewmodel.dart';

/// PL3 · Partner: register form.
class RegisterView extends StatelessWidget {
  const RegisterView({super.key, this.phone});
  final String? phone;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RegisterViewModel>.reactive(
      viewModelBuilder: () => RegisterViewModel(phone),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Future<void> _submit(BuildContext context, RegisterViewModel model) async {
    final ok = await model.submit();
    if (!ok || !context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9), shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: partnerGreen, size: 30),
        ),
        title: const Text('Request sent'),
        content: Text(
          'Thanks, ${model.firstName.text.trim()}! Our team will check '
          '${model.shopName.text.trim()} and call you on '
          '+91 ${model.phone.text} within 2 working days.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            style: bigButton(),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back to log in'),
          ),
        ],
      ),
    );
    model.back();
  }

  Widget _build(BuildContext context, RegisterViewModel model) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: 'Register as partner',
            subtitle: 'Fields with * are needed',
            onBack: model.back,
          ),
          Expanded(
            child: Form(
              key: model.formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _Section(
                    icon: Icons.person_outline_rounded,
                    title: 'Your details',
                    children: [
                      _pair(
                        _field('First name', model.firstName,
                            required: true,
                            validator: model.required,
                            caps: TextCapitalization.words),
                        _field('Last name', model.lastName,
                            required: true,
                            validator: model.required,
                            caps: TextCapitalization.words),
                      ),
                      _field('Phone number', model.phone,
                          required: true,
                          validator: model.phoneRule,
                          keyboard: TextInputType.phone,
                          maxLength: 10,
                          digits: true,
                          prefix: '+91'),
                      _field('Email', model.email,
                          required: true,
                          validator: model.emailRule,
                          keyboard: TextInputType.emailAddress),
                    ],
                  ),
                  _Section(
                    icon: Icons.storefront_outlined,
                    title: 'Shop details',
                    children: [
                      _pair(
                        _field('Shop name', model.shopName,
                            required: true,
                            validator: model.required,
                            caps: TextCapitalization.words),
                        _field('GST number', model.gst,
                            optional: true,
                            validator: model.gstRule,
                            maxLength: 15,
                            caps: TextCapitalization.characters),
                      ),
                    ],
                  ),
                  _Section(
                    icon: Icons.location_on_outlined,
                    title: 'Shop address',
                    children: [
                      _field('Address line 1', model.address1,
                          required: true, validator: model.required),
                      _field('Address line 2', model.address2, optional: true),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: _field('City', model.city,
                                    required: true,
                                    validator: model.required,
                                    caps: TextCapitalization.words)),
                            const SizedBox(width: 8),
                            Expanded(child: _stateField(model)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _field('Pincode', model.pincode,
                                    required: true,
                                    validator: model.pincodeRule,
                                    keyboard: TextInputType.number,
                                    maxLength: 6,
                                    digits: true)),
                          ]),
                    ],
                  ),
                  const SampleNote(
                      'Our team checks your request and contacts you. Details are sample.'),
                ],
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: PartnerBottomBar(
        child: FilledButton.icon(
          style: bigButton(),
          onPressed: model.isBusy ? null : () => _submit(context, model),
          icon: const Icon(Icons.send_rounded, color: AppColors.saffron),
          label: const Text('Submit request'),
        ),
      ),
    );
  }

  Widget _pair(Widget a, Widget b) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b)
      ]);

  Widget _field(
    String label,
    TextEditingController c, {
    bool required = false,
    bool optional = false,
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int? maxLength,
    bool digits = false,
    String? prefix,
    TextCapitalization caps = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FieldLabel(label, required: required, optional: optional),
        TextFormField(
          controller: c,
          validator: validator,
          keyboardType: keyboard,
          maxLength: maxLength,
          textCapitalization: caps,
          inputFormatters:
              digits ? [FilteringTextInputFormatter.digitsOnly] : null,
          style: formText,
          decoration: formInput().copyWith(
            counterText: '',
            prefixIcon: prefix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: Text(prefix,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
          ),
        ),
      ]),
    );
  }

  Widget _stateField(RegisterViewModel model) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const FieldLabel('State', required: true),
        DropdownButtonFormField<String>(
          value: model.state,
          isExpanded: true,
          validator: model.stateRule,
          style: formText,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          decoration: formInput(hint: 'Select').copyWith(
              contentPadding: const EdgeInsets.fromLTRB(12, 14, 4, 14)),
          items: [
            for (final s in RegisterViewModel.states)
              DropdownMenuItem(
                  value: s, child: Text(s, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: model.setState,
        ),
      ]),
    );
  }
}

/// White card with "◎ Your details" title.
class _Section extends StatelessWidget {
  const _Section(
      {required this.icon, required this.title, required this.children});
  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ShadowCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 2),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
}
