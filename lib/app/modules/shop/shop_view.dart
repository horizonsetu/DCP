import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'cloth_details_sheet.dart';
import 'shop_viewmodel.dart';

/// Shop details + price list. Customer adds items (one shop per order).
class ShopView extends StatelessWidget {
  const ShopView({super.key, required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ShopViewModel>.reactive(
      viewModelBuilder: () => ShopViewModel(shop),
      builder: (context, model, child) => _build(context, model),
    );
  }

  /// ADD / + open the "add cloth" sheet; − removes the last piece.
  Future<void> _onQty(BuildContext context, ShopViewModel model, ClothItem item,
      int qty) async {
    if (qty < (model.cart[item] ?? 0)) return model.removePiece(item);
    final answers = await showClothDetailsSheet(context, item);
    if (answers != null) model.addPiece(item, answers);
  }

  Widget _build(BuildContext context, ShopViewModel model) {
    final shop = model.shop;
    final t = Theme.of(context).textTheme;
    final categories = model.categories;

    return Scaffold(
      appBar: AppBar(title: const Text('Shop Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(shop.name, style: t.titleLarge)),
                  RatingText(rating: shop.rating, count: shop.ratingCount),
                ]),
                const SizedBox(height: 10),
                _line(Icons.location_on_outlined,
                    '${shop.area} · ${shop.distanceKm} km · open till ${shop.openTill}'),
                _line(
                    Icons.schedule_rounded,
                    shop.hasExpress
                        ? '4–5 days · Express in 2 days'
                        : '4–5 days'),
                _line(Icons.verified_outlined, 'Verified shop on DryClean Pe',
                    color: AppColors.greenText),
                const SizedBox(height: 4),
                const SampleTag(text: 'sample shop'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(children: [
            Expanded(
                child: _Perk(
                    icon: 'free_pickup',
                    title: 'Free pickup',
                    sub: 'and delivery')),
            SizedBox(width: 8),
            Expanded(
                child: _Perk(
                    icon: 'bill_upfront',
                    title: 'Bill upfront',
                    sub: 'no surprises')),
            SizedBox(width: 8),
            Expanded(
                child: _Perk(
                    icon: 'otp_lock',
                    title: 'OTP safe',
                    sub: 'every handover')),
          ]),
          for (final cat in categories) ...[
            const SizedBox(height: 20),
            Center(
              child: Text(cat.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            for (final item in shop.menu.where((i) => i.category == cat))
              _ItemRow(
                  item: item,
                  qty: model.cart[item] ?? 0,
                  onChanged: (q) => _onQty(context, model, item, q)),
          ],
        ],
      ),
      bottomNavigationBar: model.count == 0
          ? null
          : BottomActionBar(
              child: SummaryButton(
                title:
                    '${model.count} item${model.count == 1 ? '' : 's'} added · ${rupees(model.total)}',
                subtitle: 'Pickup & delivery free',
                action: 'Choose pickup',
                onTap: model.goToCheckout,
              ),
            ),
    );
  }

  Widget _line(IconData icon, String text, {Color color = AppColors.ink}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(icon,
              size: 18,
              color: color == AppColors.ink ? AppColors.saffronDk : color),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text, style: TextStyle(fontSize: 11, color: color))),
        ]),
      );
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.title, required this.sub});
  final String icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        AssetIcon(icon, size: 18, color: AppColors.navy),
        const SizedBox(width: 6),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 9.5, fontWeight: FontWeight.w600)),
            Text(sub,
                style: const TextStyle(fontSize: 8, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(
      {required this.item, required this.qty, required this.onChanged});
  final ClothItem item;
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          ClothIcon(item.iconAsset, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${rupees(item.pricePerPiece)} / piece',
                    style: const TextStyle(fontSize: 11)),
                if (item.note.isNotEmpty)
                  Text(item.note, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          QtyStepper(qty: qty, onChanged: onChanged),
        ],
      ),
    );
  }
}
