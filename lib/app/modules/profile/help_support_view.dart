import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'help_support_viewmodel.dart';

/// Profile → Help & support. Opened as its own page, so no bottom tabs.
class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  static const _whatsAppGreen = Color(0xFF3F8A24);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HelpSupportViewModel>.reactive(
      viewModelBuilder: () => HelpSupportViewModel(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, HelpSupportViewModel model) {
    Future<void> run(Future<bool> Function() action, String failText) async {
      final ok = await action();
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failText)));
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader(
            title: 'Help & support',
            subtitle: 'We\u2019re here to help',
            onBack: model.back,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                const _Banner(),
                const SizedBox(height: 14),
                _ContactCard(
                  icon: Icons.phone_outlined,
                  tint: AppColors.navyTint,
                  iconColor: AppColors.navy,
                  title: 'Call us',
                  subtitle: model.phoneText,
                  button: FilledButton.icon(
                    style: _buttonStyle(AppColors.navy),
                    onPressed: () =>
                        run(model.call, 'Could not open the phone app.'),
                    icon: const Icon(Icons.phone_outlined,
                        size: 18, color: AppColors.saffron),
                    label: const Text('Call now'),
                  ),
                ),
                const SizedBox(height: 12),
                _ContactCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  tint: AppColors.greenTint,
                  iconColor: AppColors.greenText,
                  title: 'WhatsApp',
                  subtitle: 'Chat on ${model.phoneText}',
                  button: FilledButton.icon(
                    style: _buttonStyle(_whatsAppGreen),
                    onPressed: () =>
                        run(model.whatsApp, 'Could not open WhatsApp.'),
                    icon: const Icon(Icons.chat_bubble_outline_rounded,
                        size: 18, color: Colors.white),
                    label: const Text('Open WhatsApp'),
                  ),
                ),
                const SizedBox(height: 12),
                _ContactCard(
                  icon: Icons.mail_outline_rounded,
                  tint: AppColors.saffronTint,
                  iconColor: AppColors.saffronDk,
                  title: 'Email',
                  subtitle: model.email,
                  button: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      side: const BorderSide(color: AppColors.navy, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () =>
                        run(model.writeEmail, 'No email app found.'),
                    icon: const Icon(Icons.mail_outline_rounded, size: 18),
                    label: const Text('Write an email'),
                  ),
                ),
                const SizedBox(height: 14),
                const SampleNote('Keep your order number ready, like #DC1042.'),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  static ButtonStyle _buttonStyle(Color bg) => FilledButton.styleFrom(
        backgroundColor: bg,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
}

/// Navy "How can we help?" card with a faint wheel on the right.
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
      child: Stack(children: [
        const Positioned(
          right: -30,
          top: -30,
          child: SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(painter: WheelPainter())),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('How can we help?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text(
                  'Questions about an order, pickup or a refund? Reach DryClean Pe support any way you like.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 11, height: 1.45)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.button,
  });
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return ShadowCard(
      child: Column(children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: tint, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 14),
        button,
      ]),
    );
  }
}
