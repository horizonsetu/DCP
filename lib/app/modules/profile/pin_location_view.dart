import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stacked/stacked.dart';

import 'pin_location_viewmodel.dart';

/// Pin location on map: "Set your pickup point". Full screen, no bottom tabs.
/// Real Google Map (key: README "Google Maps"); the pin stays in the middle.
class PinLocationView extends StatelessWidget {
  const PinLocationView({super.key, this.args});
  final PinLocationArgs? args;

  /// Space under the map kept for the bottom sheet. The pin sits in the
  /// middle of the area above it, and so does the map's centre.
  static const double sheetSpace = 230;

  /// Moves the pin up so its tip (not the middle of the label + icon)
  /// is on the map centre.
  static const double pinLift = 34;

  static void _notice(BuildContext context, LocationNotice? n) {
    if (n == null || !context.mounted) return;
    final open = n.openSettings;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(n.message),
        action: open == null
            ? null
            : SnackBarAction(label: 'Settings', onPressed: () => open()),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PinLocationViewModel>.reactive(
      viewModelBuilder: () => PinLocationViewModel(args),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, PinLocationViewModel model) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        // Map (drag to move)
        Positioned.fill(
          child: GoogleMap(
            initialCameraPosition: model.initialCamera,
            onMapCreated: model.onMapCreated,
            onCameraMoveStarted: model.cameraMoveStarted,
            onCameraMove: model.cameraMove,
            onCameraIdle: model.cameraIdle,
            // Map centre = pin (above the bottom sheet); keeps the Google
            // logo visible.
            padding: const EdgeInsets.only(bottom: sheetSpace),
            myLocationEnabled: model.locationAllowed,
            myLocationButtonEnabled: false, // our own button below
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
          ),
        ),
        // Pin in the middle of the map area
        Positioned.fill(
          bottom: sheetSpace,
          child: IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -pinLift),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: model.moving ? 0 : 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Text('Porter will come here',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 150),
                    offset: Offset(0, model.moving ? -0.25 : 0),
                    child: const Icon(Icons.location_on_rounded,
                        size: 52, color: AppColors.saffronDk),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: Container(
                      width: 20,
                      height: 7,
                      decoration: BoxDecoration(
                          color: const Color(0x33000000),
                          borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        // Header + search
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(children: [
              Row(children: [
                BackSquareButton(onTap: model.back),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: softShadow,
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Set your pickup point',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy)),
                        Text('Move the map to place the pin',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: softShadow,
                ),
                child: Column(children: [
                  TextField(
                    controller: model.searchController,
                    focusNode: model.searchFocus,
                    onChanged: model.searchChanged,
                    onSubmitted: (q) async {
                      final message = await model.search(q);
                      if (message != null && context.mounted) {
                        _notice(context, LocationNotice(message));
                      }
                    },
                    style: formText,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search area, street or landmark',
                      hintStyle: const TextStyle(
                          fontSize: 12.5, color: AppColors.muted),
                      prefixIcon: const Icon(Icons.search_rounded,
                          size: 20, color: AppColors.muted),
                      suffixIcon: model.searching
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox.square(
                                dimension: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  if (model.searchController.text.trim().length >= 3 &&
                      !model.searching) ...[
                    const Divider(),
                    if (model.suggestions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                        child: Text(
                            model.loadingSuggestions
                                ? 'Searching…'
                                : 'No suggestions. Press search on the keyboard',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                      ),
                    for (final p in model.suggestions.take(5))
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.location_on_outlined,
                            size: 18, color: AppColors.saffronDk),
                        title: Text(p.main,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        subtitle: p.secondary.isEmpty
                            ? null
                            : Text(p.secondary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 10, color: AppColors.muted)),
                        onTap: () async {
                          final message = await model.pickSuggestion(p);
                          if (message != null && context.mounted) {
                            _notice(context, LocationNotice(message));
                          }
                        },
                      ),
                  ],
                ]),
              ),
            ]),
          ),
        ),
        // Bottom sheet
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 14),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: softShadow,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final notice = await model.useMyLocation();
                        if (context.mounted) _notice(context, notice);
                      },
                      child: const Icon(Icons.navigation_outlined,
                          color: AppColors.navy),
                    ),
                  ),
                ),
              ),
              _bottomSheet(context, model),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _bottomSheet(BuildContext context, PinLocationViewModel model) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 18, 16, 14 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.saffronTint,
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.location_on_outlined,
                size: 20, color: AppColors.saffronDk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    model.findingAddress || model.place == null
                        ? 'Finding address…'
                        : model.place!.name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                    model.place?.line ??
                        'Hold on while we read the address under the pin',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted, height: 1.4)),
              ],
            ),
          ),
          GestureDetector(
            onTap: model.focusSearch,
            child: const Text('Change',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.saffronDk,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.saffronDk)),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: AppColors.greenTint,
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.local_shipping_outlined,
                  size: 16, color: AppColors.greenText),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                  'Pickup and delivery are free inside our Delhi NCR service area.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.greenText)),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: model.canConfirm ? model.confirm : null,
          icon: const Icon(Icons.check_rounded, color: AppColors.saffron),
          label: const Text('Confirm location'),
        ),
      ]),
    );
  }
}
