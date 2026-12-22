import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';
import 'package:url_launcher/url_launcher.dart';

/// Profile → Help & support: call, WhatsApp or email.
class HelpSupportViewModel extends BaseViewModel {
  String get phoneText => AppConstants.SUPPORT_PHONE_TEXT;
  String get email => AppConstants.SUPPORT_EMAIL;

  /// Each returns false if no app could open it.
  Future<bool> call() =>
      _open(Uri(scheme: 'tel', path: AppConstants.SUPPORT_PHONE));

  Future<bool> whatsApp() => _open(Uri.parse(
      'https://wa.me/${AppConstants.SUPPORT_WHATSAPP}?text=${Uri.encodeComponent('Hi DryClean Pe, I need help with my order.')}'));

  Future<bool> writeEmail() => _open(Uri(
        scheme: 'mailto',
        path: AppConstants.SUPPORT_EMAIL,
        query: 'subject=${Uri.encodeComponent('DryClean Pe help')}',
      ));

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  void back() => Modular.to.pop();
}
