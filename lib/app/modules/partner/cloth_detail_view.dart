import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'cloth_detail_viewmodel.dart';
import 'partner_widgets.dart';

/// P4 · Partner: cloth details.
class ClothDetailView extends StatelessWidget {
  const ClothDetailView({super.key, required this.args});
  final PartnerClothArgs args;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ClothDetailViewModel>.reactive(
      viewModelBuilder: () => ClothDetailViewModel(args),
      builder: (context, model, child) => PopScope(
        canPop: !args.markVerified,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) model.back();
        },
        child: _build(context, model),
      ),
    );
  }

  Widget _build(BuildContext context, ClothDetailViewModel model) {
    final o = model.order;
    final p = model.piece;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: pieceTitle(o, args.index),
            subtitle: '#${o.id} \u00B7 cloth ${model.number} of ${o.count}',
            onBack: model.back,
            trailing: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < o.count; i++)
                  Container(
                    width: i == args.index ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color:
                          i == args.index ? AppColors.saffronDk : partnerGreen,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                // Photos
                SizedBox(
                  height: 190,
                  child: Row(children: [
                    Expanded(
                      flex: p.customerPhoto ? 3 : 1,
                      child: _BigPhoto(
                          label: 'Pickup photo',
                          seed: args.index,
                          stain: p.hasIssue),
                    ),
                    if (p.customerPhoto) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: _BigPhoto(
                            label: 'Customer photo',
                            seed: args.index + 1,
                            stain: p.hasIssue),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 12),
                ShadowCard(
                  child: Row(children: [
                    ClothIcon(p.item.iconAsset, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.item.name,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            Text(
                                p.partsText.isNotEmpty
                                    ? p.partsText
                                    : (p.item.note.isNotEmpty
                                        ? p.item.note
                                        : '1 ${p.item.unit}'),
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.muted)),
                          ]),
                    ),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(rupees(p.item.pricePerPiece),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Tag(p.tag,
                              icon: Icons.sell_outlined,
                              bg: AppColors.navyTint,
                              fg: AppColors.navy),
                        ]),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.navyTint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.person_outline_rounded,
                              size: 16, color: AppColors.navy),
                          SizedBox(width: 6),
                          Text('CUSTOMER SAID',
                              style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy)),
                        ]),
                        const SizedBox(height: 8),
                        _said('Fabric', InfoChip(p.fabricText)),
                        _said('Work', InfoChip(p.workText)),
                        _said(
                            'Issues', InfoChip(p.issuesText, warn: p.hasIssue)),
                        if (p.details.note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(children: [
                              const Icon(Icons.outlined_flag_rounded,
                                  size: 14, color: AppColors.muted),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text('\u201C${p.details.note}\u201D',
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        fontStyle: FontStyle.italic)),
                              ),
                            ]),
                          ),
                      ]),
                ),
                const SizedBox(height: 12),
                const InfoBox(
                  text:
                      'View only. Pickup photo and customer details help settle any damage report later.',
                ),
              ],
            ),
          ),
        ]),
      ),
      bottomNavigationBar: PartnerBottomBar(
        child: FilledButton.icon(
          style: bigButton(),
          onPressed: model.back,
          icon:
              const Icon(Icons.chevron_left_rounded, color: AppColors.saffron),
          label: const Text('Back to clothes list'),
        ),
      ),
    );
  }

  Widget _said(String label, Widget chip) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(
              width: 64,
              child: Text(label,
                  style:
                      const TextStyle(fontSize: 11.5, color: AppColors.muted))),
          chip,
        ]),
      );
}

class _BigPhoto extends StatelessWidget {
  const _BigPhoto(
      {required this.label, required this.seed, required this.stain});
  final String label;
  final int seed;
  final bool stain;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      return Stack(children: [
        PhotoBox(
            seed: seed, size: c.maxWidth, height: c.maxHeight, stain: stain),
        Positioned(
          left: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(8)),
            child: Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ]);
    });
  }
}
