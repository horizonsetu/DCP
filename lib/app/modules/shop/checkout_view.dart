import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'checkout_viewmodel.dart';
import 'cloth_details_sheet.dart';

/// Review items → pick PICKUP slot → delivery speed → bill → payment → Send request.
/// The customer does not choose a delivery time; we only show the expected date.
class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key, required this.args, this.clock});
  final CheckoutArgs args;

  /// Tests only: a fixed "now" for the pickup day / slots.
  @visibleForTesting
  final DateTime? clock;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CheckoutViewModel>.reactive(
      viewModelBuilder: () => CheckoutViewModel(args, clock: clock),
      builder: (context, model, child) => _build(context, model),
    );
  }

  /// + opens the "add cloth" sheet; − removes the last piece.
  Future<void> _onQty(BuildContext context, CheckoutViewModel model,
      ClothItem item, int qty) async {
    if (qty < (model.cart[item] ?? 0)) return model.removePiece(item);
    final answers = await showClothDetailsSheet(context, item);
    if (answers != null) model.addPiece(item, answers);
  }

  Widget _build(BuildContext context, CheckoutViewModel model) {
    final shop = model.shop;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(shop.name),
          Text('${shop.area} · delivery in 4–5 days', style: t.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Items
          AppCard(
            child: Column(children: [
              for (final e in model.cart.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    ClothIcon(e.key.iconAsset, url: e.key.imageUrl, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(e.key.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w500))),
                    QtyStepper(
                        qty: e.value,
                        onChanged: (q) => _onQty(context, model, e.key, q)),
                    SizedBox(
                      width: 56,
                      child: Text(rupees(e.key.pricePerPiece * e.value),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                    onPressed: model.addMoreClothes,
                    child: const Text('+ Add more clothes')),
              ),
            ]),
          ),
          const SizedBox(height: 12),

          // Pickup: day (chips + calendar for up to one month) and 1-hour slot.
          _PickupCard(
              model: model, onCalendar: () => _pickDate(context, model)),
          const SizedBox(height: 12),

          // Delivery speed (no delivery time choice, only expected date)
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ChoiceTile(
                selected: model.speed == DeliverySpeed.standard,
                title: 'Standard · 4–5 days',
                subtitle: model.standardBy,
                trailing: const Text('FREE',
                    style: TextStyle(
                        color: AppColors.greenText,
                        fontWeight: FontWeight.w600)),
                onTap: () => model.setSpeed(DeliverySpeed.standard),
              ),
              if (shop.hasExpress)
                ChoiceTile(
                  selected: model.speed == DeliverySpeed.express,
                  title: 'Express · 2 days',
                  subtitle: model.expressBy,
                  trailing: Text('+${rupees(model.expressFeeAmount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => model.setSpeed(DeliverySpeed.express),
                ),
            ]),
          ),
          const SizedBox(height: 12),

          // Bill (shown upfront)
          AppCard(
            child: Column(children: [
              const SectionTitle('Bill details',
                  trailing: SampleTag(text: 'sample prices')),
              _billRow('Item total', rupees(model.itemTotal)),
              if (model.expressFee > 0)
                _billRow('Express delivery', rupees(model.expressFee)),
              _billRow('Pickup & delivery', 'FREE',
                  valueColor: AppColors.greenText),
              const Divider(height: 20),
              _billRow('To pay (incl. taxes)', rupees(model.total), bold: true),
            ]),
          ),
          const SizedBox(height: 12),

          // Payment choice
          AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionTitle('Pay using'),
              ChoiceTile(
                selected: model.payment == PaymentMode.payNow,
                title: 'Pay now (online)',
                subtitle: 'UPI or card. Full refund if the shop says no.',
                onTap: () => model.setPayment(PaymentMode.payNow),
              ),
              ChoiceTile(
                selected: model.payment == PaymentMode.payAtDelivery,
                title: 'Pay at delivery',
                subtitle: 'Cash or online to the Porter when clothes come back',
                onTap: () => model.setPayment(PaymentMode.payAtDelivery),
              ),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: SummaryButton(
          title: '${rupees(model.total)} total',
          subtitle: model.payment == PaymentMode.payNow
              ? 'Pay now'
              : 'Pay at delivery',
          action: 'Send request',
          onTap: model.sendRequest,
        ),
      ),
    );
  }

  /// Calendar for any day from today up to one month ahead.
  Future<void> _pickDate(BuildContext context, CheckoutViewModel model) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: model.calendarDay,
      firstDate: model.today,
      lastDate: model.lastDay,
      currentDate: model.today,
      selectableDayPredicate: model.isDayOpen,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Select pickup date',
      cancelText: 'Cancel',
      confirmText: 'Done',
      builder: (context, child) =>
          Theme(data: _calendarTheme(Theme.of(context)), child: child!),
    );
    if (picked != null) model.pickDay(picked);
  }

  ThemeData _calendarTheme(ThemeData base) {
    WidgetStateProperty<Color?> pick(Color? selected, Color? other,
            {Color? disabled}) =>
        WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return disabled;
          return s.contains(WidgetState.selected) ? selected : other;
        });
    return base.copyWith(
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          textStyle: const TextStyle(
              fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        headerBackgroundColor: AppColors.navy,
        headerForegroundColor: AppColors.white,
        headerHelpStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w500),
        headerHeadlineStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w600),
        weekdayStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.muted),
        dayStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500),
        dayForegroundColor: pick(AppColors.white, AppColors.ink,
            disabled: AppColors.muted.withOpacity(0.35)),
        dayBackgroundColor: pick(AppColors.navy, null),
        todayForegroundColor: pick(AppColors.white, AppColors.saffronDk,
            disabled: AppColors.muted.withOpacity(0.35)),
        todayBackgroundColor: pick(AppColors.navy, null),
        todayBorder: const BorderSide(color: AppColors.saffron, width: 1.5),
        yearForegroundColor: pick(AppColors.white, AppColors.ink,
            disabled: AppColors.muted.withOpacity(0.35)),
        yearBackgroundColor: pick(AppColors.navy, null),
        dividerColor: AppColors.line,
      ),
    );
  }

  Widget _billRow(String label, String value,
          {Color? valueColor, bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                  color: bold ? AppColors.ink : AppColors.muted)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                  color: valueColor)),
        ]),
      );
}

/// Pickup card: date chips (+ calendar) → time slots by part of day → summary.
class _PickupCard extends StatelessWidget {
  const _PickupCard({required this.model, required this.onCalendar});
  final CheckoutViewModel model;
  final VoidCallback onCalendar;

  static const _groupIcons = {
    'Morning': Icons.wb_twilight_rounded,
    'Afternoon': Icons.wb_sunny_outlined,
    'Evening': Icons.nights_stay_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final custom = model.isCustomDay;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Date
        SectionTitle('Pickup date',
            trailing: Text(
                'Book up to ${model.lastDay.day} ${monthName(model.lastDay)}',
                style: t.bodySmall)),
        Row(children: [
          _DayChip(
            top: 'Today',
            label: CheckoutViewModel.now,
            bottom: CheckoutViewModel.nowEtaShort,
            on: model.isNow,
            enabled: model.nowOpen,
            now: true,
            onTap: model.pickNow,
          ),
          for (final d in model.quickDays)
            _DayChip(
              top: d == model.today ? 'Today' : dayName(d),
              label: '${d.day}',
              bottom: monthName(d),
              on: !model.isNow && model.day == d,
              enabled: model.isDayOpen(d),
              onTap: () => model.pickDay(d),
            ),
          _DayChip(
            top: custom ? dayName(model.day) : 'More',
            label: custom ? '${model.day.day}' : null,
            bottom: custom ? monthName(model.day) : 'dates',
            on: custom,
            calendar: true,
            onTap: onCalendar,
          ),
        ]),
        const SizedBox(height: 18),

        // Time ("Now" needs no slot)
        if (!model.isNow)
          SectionTitle('Pickup time',
              trailing: Text('1-hour slots', style: t.bodySmall)),
        if (!model.isNow)
          for (final g in CheckoutViewModel.slotGroups.entries) ...[
            Row(children: [
              Icon(_groupIcons[g.key], size: 14, color: AppColors.saffronDk),
              const SizedBox(width: 6),
              Text(g.key,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted)),
            ]),
            const SizedBox(height: 8),
            LayoutBuilder(builder: (context, c) {
              const gap = 8.0;
              final w = (c.maxWidth - gap * 2) / 3;
              return Wrap(spacing: gap, runSpacing: gap, children: [
                for (final h in g.value)
                  _SlotChip(
                    width: w,
                    label: slotLabel(h),
                    on: model.hour == h,
                    enabled: model.isSlotOpen(h),
                    onTap: () => model.pickHour(h),
                  ),
              ]);
            }),
            const SizedBox(height: 14),
          ],

        // Summary
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.saffronTint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            Icon(
                model.isNow
                    ? Icons.bolt_rounded
                    : Icons.event_available_rounded,
                size: 18,
                color: AppColors.saffronDk),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(TextSpan(
                style: const TextStyle(fontSize: 12, color: AppColors.ink),
                children: [
                  TextSpan(text: model.isNow ? 'Pickup ' : 'Pickup on '),
                  TextSpan(
                      text: model.pickupLabel,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              )),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// One day in the date row. The last one opens the calendar.
class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.top,
    required this.bottom,
    required this.on,
    required this.onTap,
    this.label,
    this.enabled = true,
    this.calendar = false,
    this.now = false,
  });
  final String top;
  final String? label; // null → calendar icon
  final String bottom;
  final bool on;
  final bool enabled;
  final bool calendar;
  final bool now; // the "Now" chip: bolt icon above the label
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? AppColors.white : AppColors.ink;
    final sub = on ? AppColors.white.withOpacity(0.8) : AppColors.muted;
    final Color bg = on
        ? AppColors.navy
        : calendar
            ? AppColors.saffronTint
            : AppColors.white;
    final Color border = on
        ? AppColors.navy
        : calendar
            ? AppColors.saffron.withOpacity(0.5)
            : AppColors.line;

    return Expanded(
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            height: 66,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Stack(children: [
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (now)
                    Icon(Icons.bolt_rounded,
                        size: 14,
                        color: on ? AppColors.saffron : AppColors.saffronDk)
                  else
                    Text(top, style: TextStyle(fontSize: 9, color: sub)),
                  const SizedBox(height: 1),
                  if (label == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Icon(Icons.calendar_month_rounded,
                          size: 18, color: AppColors.saffronDk),
                    )
                  else
                    Text(label!,
                        style: TextStyle(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: fg)),
                  Text(bottom,
                      style: TextStyle(
                          fontSize: 9,
                          color: calendar && !on ? AppColors.saffronDk : sub)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One 1-hour pickup slot.
class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.width,
    required this.label,
    required this.on,
    required this.enabled,
    required this.onTap,
  });
  final double width;
  final String label;
  final bool on;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: width,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on
              ? AppColors.navy
              : enabled
                  ? AppColors.white
                  : AppColors.cream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? AppColors.navy : AppColors.line),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            fontWeight: on ? FontWeight.w600 : FontWeight.w500,
            color: on
                ? AppColors.white
                : enabled
                    ? AppColors.ink
                    : AppColors.muted.withOpacity(0.45),
            decoration: enabled ? null : TextDecoration.lineThrough,
            decorationColor: AppColors.muted.withOpacity(0.45),
          ),
        ),
      ),
    );
  }
}
