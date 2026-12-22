import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stacked/stacked.dart';

/// Edit name, email and photo. The mobile number is changed with an OTP.
/// TODO: save with the profile API when AppConfig.useSampleData is false.
class EditProfileViewModel extends BaseViewModel {
  final _state = AppState.instance;
  final ImagePicker _picker = ImagePicker();
  final formKey = GlobalKey<FormState>();

  late final nameController = TextEditingController(text: _state.name);
  late final emailController = TextEditingController(text: _state.email);
  late String? photoPath = _state.photoPath;

  String get phone => _state.displayPhone;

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

  bool save() {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    _state.updateProfile(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      photoPath: photoPath,
    );
    Modular.to.pop();
    return true;
  }

  void back() => Modular.to.pop();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
