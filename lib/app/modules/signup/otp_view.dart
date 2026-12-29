import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:stacked/stacked.dart';

import 'otp_viewmodel.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key, required this.args});
  final OtpArgs args;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<OtpViewModel>.reactive(
      viewModelBuilder: () => OtpViewModel(args),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Future<void> _verify(BuildContext context, OtpViewModel model) async {
    final message = await model.verify();
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _build(BuildContext context, OtpViewModel model) {
    final t = Theme.of(context).textTheme;
    final p = model.phone;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
              child: Image.asset('assets/illustrations/otp_phone.png',
                  height: 150)),
          const SizedBox(height: 16),
          if (model.isPartner)
            const Text('SHOP PARTNER',
                style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.saffronDk)),
          Text('Enter the 6-digit code', style: t.headlineSmall),
          const SizedBox(height: 4),
          Wrap(children: [
            Text('Sent by SMS to +91 ${p.substring(0, 5)} ${p.substring(5)}  ',
                style: t.bodySmall),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Text('Edit',
                  style: TextStyle(
                      fontSize: 10,
                      color: AppColors.saffronDk,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 20),
          _OtpBoxes(
              controller: model.codeController, onChanged: model.onCodeChanged),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(Icons.schedule_rounded,
                size: 16, color: AppColors.saffronDk),
            const SizedBox(width: 6),
            model.seconds > 0
                ? Text(
                    'Resend code in ${model.seconds ~/ 60}:${(model.seconds % 60).toString().padLeft(2, '0')}',
                    style: t.bodySmall)
                : GestureDetector(
                    onTap: () async {
                      final message = await model.resend();
                      if (message != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text(message)));
                      }
                    },
                    child: const Text('Resend code',
                        style: TextStyle(
                            color: AppColors.saffronDk,
                            fontWeight: FontWeight.w600)),
                  ),
          ]),
          const SizedBox(height: 20),
          InfoBox(
            icon: Icons.shield_outlined,
            text: model.isPartner
                ? 'We only use your number to log you in and to send new order alerts.'
                : 'We only use your number to log you in and to share order updates.',
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: model.canVerify ? () => _verify(context, model) : null,
          icon: const Icon(Icons.check_rounded),
          label:
              Text(model.isPartner ? 'Verify & log in' : 'Verify & continue'),
        ),
      ),
    );
  }
}

/// 6 boxes drawn over one hidden TextField (simple and keyboard-friendly).
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    return Stack(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (i) {
            final active = i == text.length;
            return Container(
              width: 48,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active
                      ? AppColors.saffron
                      : (i < text.length ? AppColors.navy : AppColors.line),
                  width: active || i < text.length ? 2 : 1,
                ),
              ),
              child: Text(i < text.length ? text[i] : '',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w600)),
            );
          }),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              showCursor: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => onChanged(),
            ),
          ),
        ),
      ],
    );
  }
}
