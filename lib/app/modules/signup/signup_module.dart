import 'package:flutter_modular/flutter_modular.dart';

import 'login_view.dart';
import 'otp_view.dart';
import 'otp_viewmodel.dart';

/// Login → OTP. Mounted at '/signup' in AppModule.
class SignupModule extends Module {
  @override
  final List<Bind> binds = [];

  @override
  final List<ModularRoute> routes = [
    ChildRoute('/', child: (_, args) => const LoginView()),
    ChildRoute('/otp', child: (_, args) => OtpView(args: args.data as OtpArgs)),
  ];
}
