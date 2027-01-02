import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/home_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'home_viewmodel.dart';
import 'shop_filter_sheets.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeViewModel>.reactive(
      viewModelBuilder: () => HomeViewModel(),
      onViewModelReady: (model) => model.init(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Future<void> _openFilters(BuildContext context, HomeViewModel model) async {
    final picked = await showFiltersSheet(
      context,
      current: model.filters,
      clothTypes: model.clothTypes,
      countFor: model.countFor,
    );
    if (picked != null) model.setFilters(picked);
  }

  Widget _build(BuildContext context, HomeViewModel model) {
    final t = Theme.of(context).textTheme;
    final shops = model.shops;
    final appShops = shops.length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          final message = await model.refresh();
          if (message != null && context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Address header
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: model.openAddresses,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        const AssetIcon('location_pin',
                            color: AppColors.saffronDk),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Flexible(
                                  child: Text(model.addressLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14)),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded,
                                    size: 20, color: AppColors.ink),
                              ]),
                              Text(model.address,
                                  style: t.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppColors.navy,
                  child: Text(model.initial,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (model.banners.isEmpty)
              const _PromoBanner()
            else
              _Banners(banners: model.banners),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                  child:
                      Text('What do you want cleaned?', style: t.titleMedium)),
              if (model.hasMoreCategories)
                InkWell(
                  onTap: model.viewAllCategories,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('View all',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.saffronDk)),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_right_rounded,
                          size: 18, color: AppColors.saffronDk),
                    ]),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final c in model.categories)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => model.openCategory(c),
                      child: Column(children: [
                        ClothIcon(c.iconAsset, url: c.imageUrl),
                        const SizedBox(height: 6),
                        Text(c.name,
                            style: const TextStyle(fontSize: 10),
                            overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Filters · quick filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(children: [
                _FilterChip(
                  label: 'Filters',
                  icon: Icons.tune_rounded,
                  badge: model.filters.activeCount,
                  on: model.filters.activeCount > 0,
                  onTap: () => _openFilters(context, model),
                ),
                _FilterChip(
                    label:
                        'Rating ${HomeViewModel.quickRating.toStringAsFixed(1)}+',
                    on: model.ratingOn,
                    onTap: model.toggleRating),
                _FilterChip(
                    label: 'Express',
                    on: model.expressOn,
                    onTap: model.toggleExpress),
              ]),
            ),
            const SizedBox(height: 16),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(
                '$appShops dry cleaner${appShops == 1 ? '' : 's'} near you ',
                style: t.titleMedium,
              ),
              if (!model.fromServer) const SampleTag(),
            ]),
            const SizedBox(height: 12),
            if (model.loadError != null)
              Center(
                child: Column(children: [
                  Text(model.loadError!,
                      textAlign: TextAlign.center, style: t.bodySmall),
                  TextButton(
                      onPressed: model.load, child: const Text('Try again')),
                ]),
              )
            else if (shops.isEmpty)
              Center(
                child: Column(children: [
                  Image.asset('assets/illustrations/empty_no_shops.png',
                      height: 150),
                  Text(
                      model.filters.activeCount > 0
                          ? 'No shops match your filters'
                          : 'No shops near you right now',
                      style: t.titleMedium),
                  if (model.filters.activeCount > 0)
                    TextButton(
                        onPressed: model.clearFilters,
                        child: const Text('Clear filters')),
                ]),
              ),
            for (final shop in shops)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ShopCard(shop: shop, onTap: () => model.openShop(shop)),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
    this.badge = 0,
  });
  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final fg = on ? AppColors.white : AppColors.ink;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: on ? AppColors.navy : AppColors.white,
        shape: StadiumBorder(
            side: BorderSide(color: on ? AppColors.navy : AppColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 16,
                    color: on ? AppColors.saffron : AppColors.saffronDk),
                const SizedBox(width: 6),
              ],
              Text(label,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500, color: fg)),
              if (badge > 0) ...[
                const SizedBox(width: 6),
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: AppColors.saffron, shape: BoxShape.circle),
                  child: Text('$badge',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// Banners from the home API (16:9 images). Swipe when there are several.
class _Banners extends StatefulWidget {
  const _Banners({required this.banners});
  final List<HomeBanner> banners;

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: PageView.builder(
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Image.network(
              banners[i].image,
              fit: BoxFit.cover,
              // Navy box while loading; the built-in banner if it fails.
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const ColoredBox(color: AppColors.navy),
              errorBuilder: (_, __, ___) => const _PromoBanner(),
            ),
          ),
        ),
      ),
      if (banners.length > 1) ...[
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < banners.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _page ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                  color: i == _page ? AppColors.saffron : AppColors.line,
                  borderRadius: BorderRadius.circular(3)),
            ),
        ]),
      ],
    ]);
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ALWAYS FREE',
                    style: TextStyle(
                        color: AppColors.saffron,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2)),
                SizedBox(height: 4),
                Text('Pickup & delivery\non every order',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2)),
                SizedBox(height: 6),
                Text('Bill shown upfront',
                    style: TextStyle(color: Colors.white70, fontSize: 10)),
              ],
            ),
          ),
          const Icon(Icons.two_wheeler_rounded,
              size: 64, color: AppColors.saffron),
        ],
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop, required this.onTap});
  final Shop shop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: shop.photo == null
                  ? _storefront()
                  : Image.network(shop.photo!,
                      width: 96,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _storefront()),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shop.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 2),
                  RatingText(rating: shop.rating, count: shop.ratingCount),
                  const SizedBox(height: 2),
                  Text(
                      [
                        '${shop.distanceKm} km',
                        if (shop.deliveryText.isNotEmpty) shop.deliveryText,
                        if (shop.area.isNotEmpty) shop.area,
                      ].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                  if (shop.startingPrice != null) ...[
                    const SizedBox(height: 2),
                    Text('From ${rupees(shop.startingPrice!)} / piece',
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy)),
                  ],
                  const SizedBox(height: 4),
                  Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (shop.hasExpress) ...[
                          const Icon(Icons.bolt_rounded,
                              size: 15, color: AppColors.saffronDk),
                          const Text('Express 2d  ',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.saffronDk,
                                  fontWeight: FontWeight.w600)),
                        ],
                        if (shop.verified) ...[
                          const AssetIcon('verified',
                              size: 14, color: AppColors.greenText),
                          const SizedBox(width: 3),
                          const Text('Verified',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.greenText,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _storefront() =>
      Image.asset('assets/illustrations/shop_storefront.png',
          width: 96, height: 84, fit: BoxFit.cover);
}
