import 'package:dryclean_pe_customer/app/core/services/api_services.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stacked/stacked.dart';

/// Edit name, email and photo. The mobile number is changed with an OTP.
/// Live: name and email are saved with PUT /customer/profile (the photo stays
/// on the phone until there is an avatar upload API).
class EditProfileViewModel extends BaseViewModel {
  late ApiServices apiServices = Modular.get<ApiServices>();
  final _state = AppState.instance;
  final ImagePicker _picker = ImagePicker();
  final formKey = GlobalKey<FormState>();

  bool get isLive => AppConfig.isLive(LiveApi.updateProfile);
  bool get _fromApi => AppConfig.isLive(LiveApi.profile);

  late final nameController = TextEditingController(
      text: _fromApi ? (_state.profile?.name ?? '') : _state.name);
  late final emailController = TextEditingController(
      text: _fromApi ? (_state.profile?.email ?? '') : _state.email);
  late String? photoPath = _state.photoPath;

  bool saving = false;

  String get phone =>
      _fromApi ? (_state.profile?.phone ?? '') : _state.displayPhone;

  /// "98765 43210"
  String get phoneText => phone.length == 10
      ? '${phone.substring(0, 5)} ${phone.substring(5)}'
      : phone;

  String get initial {
    final n = nameController.text.trim();
    return n.isEmpty ? '?' : n[0].toUpperCase();
  }

  void nameChanged(String _) => notifyListeners();

  Future<void> pickPhoto(ImageSource source) async {
    final file = await _picker.pickImage(
        source: source, maxWidth: 800, imageQuality: 85);
    if (file == null) return;
    photoPath = file.path;
    notifyListeners();
  }

  void removePhoto() {
    photoPath = null;
    notifyListeners();
  }

  static String? validateName(String? v) =>
      (v ?? '').trim().length < 2 ? 'Enter your full name' : null;

  static String? validateEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null; // optional
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)
        ? null
        : 'Enter a valid email';
  }

  /// null = saved (page closed), '' = form errors, else the server's message.
  Future<String?> save() async {
    if (saving) return '';
    if (!(formKey.currentState?.validate() ?? false)) return '';
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    if (isLive) {
      saving = true;
      notifyListeners();
      final result = await apiServices.updateProfile(name: name, email: email);
      saving = false;
      notifyListeners();
      if (result.profile == null) return result.error ?? '';
      _state.applyProfile(result.profile!);
    }
    _state.updateProfile(
      name: isLive ? _state.name : name,
      email: isLive ? _state.email : email,
      photoPath: photoPath,
    );
    Modular.to.pop();
    return null;
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
