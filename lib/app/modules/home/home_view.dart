import 'package:dryclean_pe_customer/app/components/common.dart';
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
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Address header
          Row(
            children: [
              const AssetIcon('location_pin', color: AppColors.saffronDk),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Home',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(model.address, style: t.bodySmall),
                  ],
                ),
              ),
              const CircleAvatar(
                backgroundColor: AppColors.navy,
                child: Text('A',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _PromoBanner(),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: Text('What do you want cleaned?', style: t.titleMedium)),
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
                      ClothIcon(c.iconAsset),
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
            const SampleTag(),
          ]),
          const SizedBox(height: 12),
          if (shops.isEmpty)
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
              child: Image.asset('assets/illustrations/shop_storefront.png',
                  width: 96, height: 84, fit: BoxFit.cover),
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
                  Text('${shop.distanceKm} km · 4–5 days · ${shop.area}',
                      style: Theme.of(context).textTheme.bodySmall),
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
                        const AssetIcon('verified',
                            size: 14, color: AppColors.greenText),
                        const SizedBox(width: 3),
                        const Text('Verified',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.greenText,
                                fontWeight: FontWeight.w600)),
                      ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
