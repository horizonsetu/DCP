import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'all_categories_viewmodel.dart';

/// Home → "View all": every category in a grid. Tap one → shops for it.
class AllCategoriesView extends StatelessWidget {
  const AllCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<AllCategoriesViewModel>.reactive(
      viewModelBuilder: () => AllCategoriesViewModel(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, AllCategoriesViewModel model) {
    final t = Theme.of(context).textTheme;
    final list = model.categories;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('What do you want cleaned?'),
          Text('${model.allCategories.length} categories', style: t.bodySmall),
        ]),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: model.searchController,
            onChanged: model.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: "Search 'saree', 'silk', 'blanket'\u2026",
              prefixIcon:
                  const Icon(Icons.search_rounded, color: AppColors.muted),
              suffixIcon: model.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: model.clearQuery,
                      icon: const Icon(Icons.close_rounded,
                          size: 20, color: AppColors.muted),
                    ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? _NoMatch(query: model.query.trim())
              : _grid(model, list),
        ),
      ]),
    );
  }

  Widget _grid(AllCategoriesViewModel model, List<ClothCategory> list) {
    return GridView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) => _CategoryTile(
        category: list[i],
        fromPrice: model.fromPrice(list[i]),
        onTap: () => model.openCategory(list[i]),
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      children: [
        Image.asset('assets/illustrations/empty_no_shops.png', height: 130),
        const SizedBox(height: 8),
        Text('No match for \u201C$query\u201D',
            style: t.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text('Try a cloth name like shirt, saree or curtains.',
            style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(
      {required this.category, required this.fromPrice, required this.onTap});
  final ClothCategory category;
  final int? fromPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            ClothIcon(category.iconAsset, url: category.imageUrl, size: 58),
            const SizedBox(height: 8),
            Text(category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
            const SizedBox(height: 2),
            Text(
                fromPrice == null
                    ? 'Coming soon'
                    : 'From ${rupees(fromPrice!)}',
                style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ]),
        ),
      ),
    );
  }
}
