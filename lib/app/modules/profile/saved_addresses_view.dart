import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'saved_addresses_viewmodel.dart';

/// Profile → Saved addresses. Opened as its own page, so no bottom tabs.
class SavedAddressesView extends StatelessWidget {
  const SavedAddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SavedAddressesViewModel>.reactive(
      viewModelBuilder: () => SavedAddressesViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, SavedAddressesViewModel model) {
    final list = model.addresses;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader(
            title: 'Saved addresses',
            subtitle: 'Where Porter picks up and delivers',
            onBack: model.back,
            trailing: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
              onPressed: model.addNew,
              icon: const Icon(Icons.add_rounded,
                  size: 18, color: AppColors.saffron),
              label: const Text('Add new'),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: model.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  ShadowCard(
                    padding: const EdgeInsets.all(10),
                    child: Column(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: const MapPreview(height: 140),
                      ),
                      const SizedBox(height: 10),
                      Row(children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: AppColors.navyTint,
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.navigation_outlined,
                              size: 20, color: AppColors.navy),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Use my current location',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                              Text(model.currentLocation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 10, color: AppColors.muted)),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: model.useCurrentLocation,
                          child: const Text('Use GPS',
                              style: TextStyle(
                                  fontSize: 11,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.saffronDk)),
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  Row(children: [
                    const Text('Your addresses',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy)),
                    const Spacer(),
                    Text('${list.length} saved',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted)),
                  ]),
                  const SizedBox(height: 10),
                  if (list.isEmpty && model.loadError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(children: [
                        SampleNote(model.loadError!),
                        TextButton(
                            onPressed: model.load,
                            child: const Text('Try again')),
                      ]),
                    )
                  else if (list.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: SampleNote(
                          'No saved addresses yet. Tap "Add new" to add one.'),
                    ),
                  for (final a in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AddressCard(
                        address: a,
                        onEdit: () => model.edit(a),
                        onDelete: () => model.delete(context, a),
                        onMakeDefault: () => model.makeDefault(context, a),
                      ),
                    ),
                  if (!model.isLive)
                    const SampleNote(
                        'Names, numbers and addresses are sample.'),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Icon + tint for Home / Work / Other.
(IconData, Color, Color) addressStyle(AddressType t) => switch (t) {
      AddressType.home => (
          Icons.home_outlined,
          AppColors.saffronTint,
          AppColors.saffronDk
        ),
      AddressType.work => (
          Icons.storefront_outlined,
          AppColors.navyTint,
          AppColors.navy
        ),
      AddressType.other => (
          Icons.location_on_outlined,
          AppColors.greenTint,
          AppColors.greenText
        ),
    };

class _AddressCard extends StatelessWidget {
  const _AddressCard(
      {required this.address,
      required this.onEdit,
      required this.onDelete,
      required this.onMakeDefault});
  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMakeDefault;

  @override
  Widget build(BuildContext context) {
    final a = address;
    final (icon, tint, color) = addressStyle(a.type);
    final m = a.mobile;
    final phone =
        m.length == 10 ? '+91 ${m.substring(0, 5)} ${m.substring(5)}' : m;
    return ShadowCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      onTap: onEdit,
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(a.type.label,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  if (a.isDefault) ...[
                    const SizedBox(width: 8),
                    const Tag('Default'),
                  ],
                  const Spacer(),
                  if (a.distanceKm > 0) // API addresses have no distance
                    Text('${a.distanceKm} km',
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.muted)),
                ]),
                const SizedBox(height: 2),
                Text('${a.contactName} · $phone',
                    style: const TextStyle(
                        fontSize: 10.5, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(a.fullText,
                    style: const TextStyle(fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 10),
        const Divider(),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          if (!a.isDefault) ...[
            TextButton.icon(
              onPressed: onMakeDefault,
              style: TextButton.styleFrom(foregroundColor: AppColors.greenText),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
              label:
                  const Text('Set as default', style: TextStyle(fontSize: 12)),
            ),
            const Spacer(),
          ],
          TextButton.icon(
            onPressed: onEdit,
            style: TextButton.styleFrom(foregroundColor: AppColors.navy),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit', style: TextStyle(fontSize: 12)),
          ),
          TextButton.icon(
            onPressed: onDelete,
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFB3261E)),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: const Text('Delete', style: TextStyle(fontSize: 12)),
          ),
        ]),
      ]),
    );
  }
}
