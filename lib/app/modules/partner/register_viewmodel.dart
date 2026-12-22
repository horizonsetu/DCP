import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

/// PL3 · "Register as partner": owner, shop and address. Our team reviews it.
/// TODO: send to the API (apiServices.registerPartner) when AppConfig.useSampleData is false.
class RegisterViewModel extends BaseViewModel {
  RegisterViewModel(String? phone) {
    if (phone != null) this.phone.text = phone;
  }

  late ApiServices apiServices = Modular.get<ApiServices>();

  final formKey = GlobalKey<FormState>();
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final shopName = TextEditingController();
  final gst = TextEditingController();
  final address1 = TextEditingController();
  final address2 = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();
  String? state;

  static const states = [
    'Delhi',
    'Haryana',
    'Uttar Pradesh',
    'Maharashtra',
    'Karnataka',
    'Tamil Nadu',
    'Telangana',
    'West Bengal',
    'Gujarat',
    'Rajasthan',
    'Punjab',
    'Other',
  ];

  void setState(String? value) {
    state = value;
    notifyListeners();
  }

  String? required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? phoneRule(String? v) =>
      (v ?? '').length == 10 ? null : 'Enter 10 digits';

  String? emailRule(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Required';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)
        ? null
        : 'Enter a valid email';
  }

  /// GST is optional; if given it must be 15 letters/digits.
  String? gstRule(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    return RegExp(r'^[0-9A-Z]{15}$').hasMatch(t.toUpperCase())
        ? null
        : '15 letters / digits';
  }

  String? pincodeRule(String? v) => (v ?? '').length == 6 ? null : '6 digits';

  String? stateRule(String? v) => v == null ? 'Required' : null;

  /// True when the form is valid and the request was "sent".
  Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    setBusy(true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    setBusy(false);
    return true;
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    for (final c in [
      firstName,
      lastName,
      phone,
      email,
      shopName,
      gst,
      address1,
      address2,
      city,
      pincode
    ]) {
      c.dispose();
    }
    super.dispose();
  }
}
