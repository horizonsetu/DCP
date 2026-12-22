import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

import 'intake_viewmodel.dart';
import 'partner_state.dart';
import 'partner_widgets.dart';

/// P3 · Partner: clothes arrived (OTP & verify each cloth).
class IntakeView extends StatelessWidget {
  const IntakeView({super.key, required this.order});
  final PartnerOrder order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<IntakeViewModel>.reactive(
      viewModelBuilder: () => IntakeViewModel(order),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  void _confirm(BuildContext context, IntakeViewModel model) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(
              '${model.order.count} items received for #${model.order.id}. Attach the tags and start cleaning.')));
    model.confirm();
  }

  Widget _build(BuildContext context, IntakeViewModel model) {
    final o = model.order;
    final intake = model.isIntake;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: intake ? 'Clothes arrived' : 'Order #${o.id}',
            subtitle: intake
                ? '#${o.id} \u00B7 from Porter'
                : '${o.stage.label} \u00B7 ${o.count} items',
            onBack: model.back,
            trailing: intake
                ? const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Tag('2 steps'),
                  )
                : null,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                if (intake) ...[
                  ShadowCard(
                    child: Column(children: [
                      const _StepTitle(
                          number: 1, title: 'Enter OTP from the Porter driver'),
                      const SizedBox(height: 14),
                      _OtpBoxes(
                        controller: model.otpController,
                        matched: model.otpMatched,
                        wrong: model.otpWrong,
                        onChanged: model.onOtpChanged,
                      ),
                      const SizedBox(height: 10),
                      if (model.otpMatched)
                        const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_rounded,
                                  size: 16, color: partnerGreen),
                              SizedBox(width: 4),
                              Text('OTP matched \u00B7 bag handed over',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: partnerGreen)),
                            ])
                      else if (model.otpWrong)
                        const Text(
                            'OTP doesn\u2019t match. Ask the driver to read it again.',
                            style: TextStyle(fontSize: 11.5, color: partnerRed))
                      else
                        Text(
                            model.showSampleOtp
                                ? 'Ask the driver for the 4-digit OTP (sample: ${o.intakeOtp})'
                                : 'Ask the driver for the 4-digit OTP',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                ],
                Opacity(
                  opacity: !intake || model.otpMatched ? 1 : 0.45,
                  child: IgnorePointer(
                    ignoring: intake && !model.otpMatched,
                    child: ShadowCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (intake) ...[
                              _StepTitle(
                                number: 2,
                                title: 'Verify each cloth',
                                trailing: Tag(
                                  '${model.verified} of ${o.count}',
                                  bg: model.allVerified
                                      ? const Color(0xFFE8F5E9)
                                      : AppColors.saffronTint,
                                  fg: model.allVerified
                                      ? partnerGreen
                                      : AppColors.saffronDk,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Padding(
                                padding: EdgeInsets.only(left: 36),
                                child: Text(
                                    'Check every cloth with the customer\u2019s details and pickup photo. Tap a cloth to open it.',
                                    style: TextStyle(
                                        fontSize: 11,
                                        height: 1.4,
                                        color: AppColors.muted)),
                              ),
                            ] else
                              const Text('Clothes',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700)),
                            for (var i = 0; i < o.count; i++) ...[
                              ClothLine(
                                order: o,
                                index: i,
                                onTap: () => model.openCloth(i),
                                trailing: _Photos(
                                  piece: o.pieces[i],
                                  seed: i,
                                  showCheck: intake,
                                  onCheck: () => model.toggleVerified(i),
                                ),
                              ),
                              if (i < o.count - 1) const Divider(),
                            ],
                          ]),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.saffronTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(9)),
                      child: const Icon(Icons.sell_outlined,
                          size: 16, color: AppColors.saffronDk),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(TextSpan(
                        style: const TextStyle(fontSize: 11.5, height: 1.4),
                        children: [
                          TextSpan(text: intake ? 'Attach tags ' : 'Tags '),
                          TextSpan(
                              text: model.tagRange,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(
                              text: intake
                                  ? ' before cleaning.'
                                  : ' are on these clothes.'),
                        ],
                      )),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ]),
      ),
      bottomNavigationBar: intake
          ? PartnerBottomBar(
              child: FilledButton.icon(
                style: bigButton(bg: partnerGreen),
                onPressed:
                    model.canConfirm ? () => _confirm(context, model) : null,
                icon: const Icon(Icons.check_rounded),
                label: Text(model.canConfirm
                    ? 'Confirm ${o.count} items received'
                    : !model.otpMatched
                        ? 'Enter the OTP first'
                        : 'Check all clothes (${model.verified} of ${o.count})'),
              ),
            )
          : null,
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title, this.trailing});
  final int number;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.saffronTint,
            borderRadius: BorderRadius.circular(8)),
        child: Text('$number',
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.saffronDk)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy)),
      ),
      if (trailing != null) trailing!,
    ]);
  }
}

/// Customer + pickup photos, with a tick for "checked".
class _Photos extends StatelessWidget {
  const _Photos({
    required this.piece,
    required this.seed,
    required this.showCheck,
    required this.onCheck,
  });
  final PartnerPiece piece;
  final int seed;
  final bool showCheck;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        if (piece.customerPhoto) ...[
          PhotoBox(
              seed: seed + 1,
              size: 40,
              stain: piece.hasIssue,
              label: 'Customer'),
          const SizedBox(width: 6),
        ],
        PhotoBox(seed: seed, size: 40, stain: piece.hasIssue, label: 'Pickup'),
      ]),
      if (showCheck) ...[
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onCheck,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                piece.verified
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: piece.verified ? partnerGreen : AppColors.line),
            const SizedBox(width: 3),
            Text(piece.verified ? 'Checked' : 'Check',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: piece.verified ? partnerGreen : AppColors.muted)),
          ]),
        ),
      ],
    ]);
  }
}

/// 4 OTP boxes over one hidden field.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.controller,
    required this.matched,
    required this.wrong,
    required this.onChanged,
  });
  final TextEditingController controller;
  final bool matched;
  final bool wrong;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    final color = matched
        ? partnerGreen
        : wrong
            ? partnerRed
            : AppColors.navy;
    return Stack(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) {
          final filled = i < text.length;
          final active = i == text.length;
          return Container(
            width: 56,
            height: 60,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: matched ? const Color(0xFFF1F8F1) : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: filled
                    ? color
                    : active
                        ? AppColors.saffron
                        : AppColors.line,
                width: filled || active ? 2 : 1,
              ),
            ),
            child: Text(filled ? text[i] : '',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          );
        }),
      ),
      Positioned.fill(
        child: Opacity(
          opacity: 0,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            showCursor: false,
            enabled: !matched,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => onChanged(),
          ),
        ),
      ),
    ]);
  }
}
