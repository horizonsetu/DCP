import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'home_viewmodel.dart';

const _sheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)));

/// "Filters" sheet. Returns the new filters on "Show N shops", null if closed.
Future<ShopFilters?> showFiltersSheet(
  BuildContext context, {
  required ShopFilters current,
  required List<ClothCategory> clothTypes,
  required int Function(ShopFilters) countFor,
}) {
  return showModalBottomSheet<ShopFilters>(
    context: context,
    backgroundColor: AppColors.white,
    shape: _sheetShape,
    isScrollControlled: true,
    builder: (_) => _FiltersSheet(
        current: current, clothTypes: clothTypes, countFor: countFor),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet(
      {required this.current,
      required this.clothTypes,
      required this.countFor});
  final ShopFilters current;
  final List<ClothCategory> clothTypes;
  final int Function(ShopFilters) countFor;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late ShopFilters f = widget.current;

  /// Cloth types shown as pills; the rest are behind "See all".
  static const _clothPreviewCount = 6;

  /// Selected ones first (so they never hide behind "See all"), then the rest.
  List<ClothCategory> get _clothPreview {
    final all = widget.clothTypes;
    final picked = all.where((c) => f.clothTypes.contains(c.name));
    final others = all.where((c) => !f.clothTypes.contains(c.name));
    final n =
        picked.length > _clothPreviewCount ? picked.length : _clothPreviewCount;
    return [...picked, ...others].take(n).toList();
  }

  int get _clothMore => widget.clothTypes.length - _clothPreview.length;

  void _toggleCloth(String name) => setState(() {
        final next = Set.of(f.clothTypes);
        if (!next.remove(name)) next.add(name);
        f = f.copyWith(clothTypes: next);
      });

  Future<void> _openClothPicker() async {
    final picked = await showClothTypePicker(context,
        all: widget.clothTypes, selected: f.clothTypes);
    if (picked != null) setState(() => f = f.copyWith(clothTypes: picked));
  }

  String _km(double v) => 'Within ${v.toStringAsFixed(0)} km';
  String _rating(double v) => '${v.toStringAsFixed(1)}+';

  @override
  Widget build(BuildContext context) {
    final count = widget.countFor(f);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const _Handle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(children: [
              const Expanded(
                child: Text('Filters',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              TextButton(
                onPressed: f.activeCount == 0
                    ? null
                    : () => setState(() => f = const ShopFilters()),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.saffronDk,
                  textStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline),
                ),
                child: const Text('Clear all'),
              ),
            ]),
          ),
          const Divider(),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              children: [
                _Group('Distance', [
                  for (final v in ShopFilters.distanceOptions)
                    _Pill(
                      label: _km(v),
                      on: f.maxKm == v,
                      onTap: () => setState(() =>
                          f = f.copyWith(maxKm: () => f.maxKm == v ? null : v)),
                    ),
                ]),
                _Group('Rating', [
                  for (final v in ShopFilters.ratingOptions)
                    _Pill(
                      label: _rating(v),
                      on: f.minRating == v,
                      onTap: () => setState(() => f = f.copyWith(
                          minRating: () => f.minRating == v ? null : v)),
                    ),
                ]),
                _Group('Delivery speed', [
                  for (final v in SpeedFilter.values)
                    _Pill(
                      label: v.label,
                      on: f.speed == v,
                      onTap: () => setState(() =>
                          f = f.copyWith(speed: () => f.speed == v ? null : v)),
                    ),
                ]),
                _Group(
                  'Cloth type',
                  [
                    for (final c in _clothPreview)
                      _Pill(
                        label: c.name,
                        on: f.clothTypes.contains(c.name),
                        onTap: () => _toggleCloth(c.name),
                      ),
                    if (_clothMore > 0)
                      _MorePill(
                          label: '+$_clothMore more', onTap: _openClothPicker),
                  ],
                  last: true,
                  trailing: widget.clothTypes.length > _clothPreviewCount
                      ? InkWell(
                          onTap: _openClothPicker,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('See all (${widget.clothTypes.length})',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.saffronDk)),
                              const Icon(Icons.chevron_right_rounded,
                                  size: 18, color: AppColors.saffronDk),
                            ]),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
          _BottomButtons(
            secondary: 'Close',
            onSecondary: () => Navigator.pop(context),
            primary: count == 0
                ? 'No shops match'
                : 'Show $count shop${count == 1 ? '' : 's'}',
            onPrimary: count == 0 ? null : () => Navigator.pop(context, f),
          ),
        ]),
      ),
    );
  }
}

/// Section title + wrapped pills, with a line under it.
class _Group extends StatelessWidget {
  const _Group(this.title, this.children, {this.last = false, this.trailing});
  final String title;
  final List<Widget> children;
  final bool last;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ),
          if (trailing != null) trailing!,
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ]),
    );
  }
}

/// Rounded pill: white with a line, or navy with a saffron ✓ when on.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: on ? AppColors.navy : AppColors.white,
      shape: StadiumBorder(
          side: BorderSide(color: on ? AppColors.navy : AppColors.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (on) ...[
              const Icon(Icons.check_rounded,
                  size: 14, color: AppColors.saffron),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: on ? AppColors.white : AppColors.ink)),
          ]),
        ),
      ),
    );
  }
}

/// Dashed-look pill that opens the full cloth type list.
class _MorePill extends StatelessWidget {
  const _MorePill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.saffronTint,
      shape: StadiumBorder(
          side: BorderSide(color: AppColors.saffron.withOpacity(0.5))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.saffronDk)),
        ),
      ),
    );
  }
}

/// Full cloth type list: search + tick many. Returns the new set on Done.
Future<Set<String>?> showClothTypePicker(
  BuildContext context, {
  required List<ClothCategory> all,
  required Set<String> selected,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    backgroundColor: AppColors.white,
    shape: _sheetShape,
    isScrollControlled: true,
    builder: (_) => _ClothTypePicker(all: all, selected: selected),
  );
}

class _ClothTypePicker extends StatefulWidget {
  const _ClothTypePicker({required this.all, required this.selected});
  final List<ClothCategory> all;
  final Set<String> selected;

  @override
  State<_ClothTypePicker> createState() => _ClothTypePickerState();
}

class _ClothTypePickerState extends State<_ClothTypePicker> {
  late final Set<String> picked = Set.of(widget.selected);
  final _search = TextEditingController();
  String query = '';

  List<ClothCategory> get _shown {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return widget.all;
    return widget.all.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    final mq = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: SizedBox(
        height: mq.size.height * 0.85,
        child: SafeArea(
          top: false,
          child: Column(children: [
            const _Handle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
              child: Row(children: [
                IconButton(
                  tooltip: 'Back',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.ink),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text('Cloth type',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                TextButton(
                  onPressed: picked.isEmpty
                      ? null
                      : () => setState(() => picked.clear()),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.saffronDk,
                    textStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline),
                  ),
                  child: const Text('Clear'),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search cloth type',
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: AppColors.muted),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => setState(() {
                            _search.clear();
                            query = '';
                          }),
                          icon: const Icon(Icons.close_rounded,
                              size: 20, color: AppColors.muted),
                        ),
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                          'No cloth type matches \u201C${query.trim()}\u201D',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted)),
                    )
                  : ListView.separated(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: shown.length,
                      separatorBuilder: (_, __) =>
                          const Divider(indent: 72, endIndent: 16),
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        final on = picked.contains(c.name);
                        return InkWell(
                          onTap: () => setState(() {
                            if (!picked.remove(c.name)) picked.add(c.name);
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Row(children: [
                              ClothIcon(c.iconAsset, url: c.imageUrl, size: 42),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(c.name,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: on
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: AppColors.ink)),
                              ),
                              _CheckBox(on: on),
                            ]),
                          ),
                        );
                      },
                    ),
            ),
            _BottomButtons(
              primary: picked.isEmpty
                  ? 'Done'
                  : 'Done \u00B7 ${picked.length} selected',
              onPrimary: () => Navigator.pop(context, picked),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: on ? AppColors.navy : AppColors.white,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: on ? AppColors.navy : AppColors.line, width: 2),
      ),
      child: on
          ? const Icon(Icons.check_rounded, size: 15, color: AppColors.saffron)
          : null,
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(top: 10, bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// [Close]  [Primary] at the bottom of a sheet.
class _BottomButtons extends StatelessWidget {
  const _BottomButtons({
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
  });
  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(
        fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line))),
      child: Row(children: [
        if (secondary != null) ...[
          Expanded(
            flex: 2,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line),
                shape: shape,
                textStyle: text,
              ),
              onPressed: onSecondary,
              child: Text(secondary!),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 3,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppColors.navy,
              shape: shape,
              textStyle: text,
            ),
            onPressed: onPrimary,
            child: Text(primary),
          ),
        ),
      ]),
    );
  }
}
