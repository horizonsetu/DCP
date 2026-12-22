import 'package:flutter_modular/flutter_modular.dart';

import 'home_shell_view.dart';

/// Home with bottom tabs (Home · Orders · Profile). Mounted at '/home' in AppModule.
/// Open a tab directly: `Modular.to.navigate(AppRoutes.home, arguments: 1)`.
class HomeModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/',
        child: (_, args) =>
            HomeShellView(initialTab: args.data is int ? args.data as int : 0)),
  ];
}
