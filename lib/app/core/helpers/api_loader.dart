import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// Full-screen loader shown by ApiServices while API calls run.
///
/// Counts open calls, so two calls at once show one loader that goes away
/// when the last one ends. Blocks taps on the screen underneath.
/// A call can skip it: `Options(extra: {'loader': false})`.
class ApiLoader {
  ApiLoader._();

  static OverlayEntry? _entry;
  static int _open = 0;

  /// Number of calls showing the loader (for tests).
  static int get openCalls => _open;

  static void show() {
    _open++;
    if (_entry != null) return;
    final overlay = _overlay();
    if (overlay == null) return; // before the first screen
    _entry = OverlayEntry(builder: (_) => const _LoaderView());
    overlay.insert(_entry!);
  }

  static void hide() {
    if (_open > 0) _open--;
    if (_open > 0) return;
    _entry?.remove();
    _entry = null;
  }

  /// The navigator's own context is above its overlay, so use the
  /// navigator state directly.
  static OverlayState? _overlay() {
    try {
      return Modular.routerDelegate.navigatorKey.currentState?.overlay;
    } catch (_) {
      return null;
    }
  }
}

class _LoaderView extends StatelessWidget {
  const _LoaderView();

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const ModalBarrier(dismissible: false, color: Color(0x33000000)),
      Center(
        child: Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 16,
                  offset: Offset(0, 4)),
            ],
          ),
          child: const CircularProgressIndicator(
              strokeWidth: 3, color: AppColors.saffron),
        ),
      ),
    ]);
  }
}
