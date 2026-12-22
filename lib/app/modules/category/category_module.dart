import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'all_categories_view.dart';
import 'category_shops_view.dart';

/// "What do you want cleaned?": full list (/all) and shops for one category (/). Mounted at '/category' in AppModule.
class CategoryModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/all', child: (_, __) => const AllCategoriesView()),
    ChildRoute('/',
        child: (_, args) =>
            CategoryShopsView(category: args.data as ClothCategory)),
  ];
}
