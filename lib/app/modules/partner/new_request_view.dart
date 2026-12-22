import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'new_request_viewmodel.dart';
import 'partner_state.dart';
import 'partner_widgets.dart';

/// P1 · Partner: new request.
class NewRequestView extends StatelessWidget {
  const NewRequestView({super.key, required this.order});
  final PartnerOrder order;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NewRequestViewModel>.reactive(
      viewModelBuilder: () => NewRequestViewModel(order),
      onViewModelReady: (model) =>
          model.init((m) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(m)))),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Future<void> _decline(BuildContext context, NewRequestViewModel model) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Decline #${model.order.id}?'),
        content: const Text(
            'The customer will be offered other shops near them. Too many declines can lower your shop ranking.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep it')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: partnerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (ok == true) model.decline();
  }

  Widget _build(BuildContext context, NewRequestViewModel model) {
    final o = model.order;
    final s = model.state;
    return Scaffold(
      body: Column(children: [
        PartnerTopBar(
            title: s.shop.name, onBack: () => Navigator.maybePop(context)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              // Countdown banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.saffronDk,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.notifications_active_outlined,
                        color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('New dry-clean request',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                          Text.rich(TextSpan(
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11),
                            children: [
                              TextSpan(text: '#${o.id} \u00B7 respond in '),
                              TextSpan(
                                  text: model.leftText,
                                  style: const TextStyle(
                                      color: AppColors.saffron,
                                      fontWeight: FontWeight.w700)),
                            ],
                          )),
                        ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              ShadowCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: _WhenBox(
                            icon: Icons.local_shipping_outlined,
                            label: 'Drop at shop',
                            value:
                                '${dayName(o.dropAt)}, ${clockText(o.dropAt)}',
                            sub:
                                '${o.dropAt.day} ${monthName(o.dropAt)} \u00B7 by Porter',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _WhenBox(
                            icon: Icons.event_outlined,
                            label: 'Deliver by',
                            value: shortDate(o.deliverBy),
                            sub: o.express
                                ? 'Express 2 days'
                                : 'Standard 4\u20135 days',
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      Row(children: [
                        const Expanded(
                          child: Text('Cloth details from customer',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                        const Icon(Icons.photo_camera_outlined,
                            size: 13, color: AppColors.muted),
                        const SizedBox(width: 4),
                        const Text('photo at pickup',
                            style: TextStyle(
                                fontSize: 10.5, color: AppColors.muted)),
                      ]),
                      for (var i = 0; i < o.count; i++) ...[
                        ClothLine(
                          order: o,
                          index: i,
                          onTap: () => model.openCloth(i),
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            if (o.pieces[i].customerPhoto) ...[
                              PhotoBox(
                                  seed: i,
                                  stain: o.pieces[i].hasIssue,
                                  onTap: () => model.openCloth(i)),
                              const SizedBox(width: 6),
                            ],
                            const _PickupSlot(),
                          ]),
                        ),
                        if (i < o.count - 1) const Divider(),
                      ],
                      const Divider(),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text('${o.area} \u00B7 ${o.distanceKm} km',
                              style: const TextStyle(
                                  fontSize: 11.5, color: AppColors.muted)),
                        ),
                        Text('Bill ${rupees(o.bill)}',
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700)),
                      ]),
                    ]),
              ),
              const SizedBox(height: 12),
              const SampleNote(
                  'Porter charges are paid by the shop. Amounts are sample.'),
            ],
          ),
        ),
      ]),
      bottomNavigationBar: PartnerBottomBar(
        child: Row(children: [
          Expanded(
            flex: 2,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: partnerRed,
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: partnerRed.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
              onPressed: () => _decline(context, model),
              child: const Text('Decline'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: FilledButton.icon(
              style: bigButton(bg: partnerGreen),
              onPressed: model.accept,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Accept request'),
            ),
          ),
        ]),
      ),
    );
  }
}

class _WhenBox extends StatelessWidget {
  const _WhenBox(
      {required this.icon,
      required this.label,
      required this.value,
      required this.sub});
  final IconData icon;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: AppColors.navyTint,
                borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, size: 13, color: AppColors.navy),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        ]),
        const SizedBox(height: 6),
        Text(value,
            style:
                const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
        Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
      ]),
    );
  }
}

/// Dashed-look box: the pickup photo is taken by the Porter driver later.
class _PickupSlot extends StatelessWidget {
  const _PickupSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.saffronTint.withOpacity(0.5),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.saffron.withOpacity(0.5)),
      ),
      child: const Icon(Icons.photo_camera_outlined,
          size: 16, color: AppColors.muted),
    );
  }
}
