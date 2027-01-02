import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'category_shops_viewmodel.dart';

/// Shops that clean one category (e.g. "Sarees · Shops near Okhla Vihar").
/// No bottom menu and no filter row on this page.
class CategoryShopsView extends StatelessWidget {
  const CategoryShopsView({super.key, required this.category});
  final ClothCategory category;

  /// Circle tints for the category row, in the same order as Sample.categories.
  static const _tints = [
    AppColors.navyTint,
    AppColors.saffronTint,
    AppColors.pinkTint,
    AppColors.saffronTint,
    AppColors.greenTint,
  ];

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CategoryShopsViewModel>.reactive(
      viewModelBuilder: () => CategoryShopsViewModel(category),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, CategoryShopsViewModel model) {
    final shops = model.shops;
    final name = model.category.name;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              title: name,
              subtitle: 'Shops near ${model.area}',
              onBack: model.back,
            ),
            _CategoryRow(
              categories: model.categories,
              selected: model.category,
              tints: _tints,
              onTap: model.selectCategory,
            ),
            const SizedBox(height: 12),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(
                        '${shops.length} shop${shops.length == 1 ? '' : 's'} clean ${name.toLowerCase()} ',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 2),
                        child: SampleTag(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sorted by Recommended. Prices are per ${model.category.unit}.',
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  if (shops.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(children: [
                        Image.asset('assets/illustrations/empty_no_shops.png',
                            height: 140),
                        const SizedBox(height: 8),
                        Text('No shops found',
                            style: Theme.of(context).textTheme.titleMedium),
                      ]),
                    ),
                  for (final shop in shops)
                    _ShopRow(
                      shop: shop,
                      priceLabel:
                          '${_singular(name)} from ${rupees(model.fromPrice(shop)!)}',
                      onTap: () => model.openShop(shop),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Sarees" → "Saree", "Lehenga" stays "Lehenga".
  static String _singular(String name) =>
      name.endsWith('s') ? name.substring(0, name.length - 1) : name;
}

/// Back · title + subtitle.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Row(
        children: [
          _SquareButton(icon: Icons.chevron_left_rounded, onTap: onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Icon(icon, color: AppColors.ink, size: 24),
        ),
      ),
    );
  }
}

/// Shirts · Suits · Sarees · … (scrolls) — the selected one has a saffron ring.
class _CategoryRow extends StatefulWidget {
  const _CategoryRow({
    required this.categories,
    required this.selected,
    required this.tints,
    required this.onTap,
  });
  final List<ClothCategory> categories;
  final ClothCategory selected;
  final List<Color> tints;
  final ValueChanged<ClothCategory> onTap;

  @override
  State<_CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<_CategoryRow> {
  static const _itemExtent = 66.0 + 10; // tile width + gap
  final _controller = ScrollController();

  List<ClothCategory> get categories => widget.categories;
  ClothCategory get selected => widget.selected;
  List<Color> get tints => widget.tints;
  ValueChanged<ClothCategory> get onTap => widget.onTap;

  @override
  void initState() {
    super.initState();
    // Opened from "View all" on a later category → bring it into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      final i = categories.indexWhere((c) => c.name == selected.name);
      if (i <= 0) return;
      final p = _controller.position;
      final target = i * _itemExtent - (p.viewportDimension - _itemExtent) / 2;
      _controller.jumpTo(target.clamp(0.0, p.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 94,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = categories[i];
          final on = c.name == selected.name;
          return GestureDetector(
            onTap: () => onTap(c),
            child: SizedBox(
              width: 66,
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: on ? AppColors.saffronDk : Colors.transparent,
                        width: 2.5),
                  ),
                  child: ClothIcon(c.iconAsset,
                      url: c.imageUrl, size: 54, tint: tints[i % tints.length]),
                ),
                const SizedBox(height: 6),
                Text(c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: on ? AppColors.saffronDk : AppColors.ink,
                    )),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// One shop: storefront image with "FREE PICKUP & DELIVERY", name, rating,
/// distance, Express / Verified and the "from" price for the category.
class _ShopRow extends StatelessWidget {
  const _ShopRow({
    required this.shop,
    required this.priceLabel,
    required this.onTap,
  });
  final Shop shop;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StoreImage(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shop.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.saffronTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: AppColors.saffron),
                        const SizedBox(width: 3),
                        Text(shop.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    Text('${shop.ratingCount} ratings',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500)),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.muted),
                    const SizedBox(width: 4),
                    Text('${shop.distanceKm} km · 4–5 days',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                  ]),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      if (shop.hasExpress)
                        const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.bolt_rounded,
                              size: 16, color: AppColors.saffronDk),
                          Text('Express 2d',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.saffronDk)),
                        ]),
                      const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.verified_user_outlined,
                            size: 15, color: AppColors.greenText),
                        SizedBox(width: 3),
                        Text('Verified',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.greenText)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.navyTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.sell_outlined,
                          size: 15, color: AppColors.navy),
                      const SizedBox(width: 6),
                      Text(priceLabel,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy)),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Storefront illustration with a "FREE PICKUP & DELIVERY" label at the bottom.
class _StoreImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 84,
        height: 84,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/illustrations/shop_storefront.png',
              fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.45, 1],
                colors: [Colors.transparent, Color(0xCC0B2A6F)],
              ),
            ),
          ),
          const Positioned(
            left: 7,
            right: 4,
            bottom: 7,
            child: Text('FREE PICKUP\n& DELIVERY',
                style: TextStyle(
                  fontSize: 8,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                )),
          ),
        ]),
      ),
    );
  }
}
