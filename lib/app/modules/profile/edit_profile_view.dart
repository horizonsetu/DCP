import 'dart:io';

import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stacked/stacked.dart';

import 'edit_profile_viewmodel.dart';

/// Profile → Edit profile. Opened as its own page, so no bottom tabs.
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<EditProfileViewModel>.reactive(
      viewModelBuilder: () => EditProfileViewModel(),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, EditProfileViewModel model) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: 'Edit profile',
            subtitle: 'Fields with * are needed',
            onBack: model.back,
          ),
          Expanded(
            child: Form(
              key: model.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _Avatar(
                      model: model, onPick: () => _photoSheet(context, model)),
                  const SizedBox(height: 18),
                  ShadowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Full name', required: true),
                        TextFormField(
                          controller: model.nameController,
                          style: formText,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: formInput(
                              hint: 'Your full name',
                              icon: Icons.person_outline_rounded),
                          validator: EditProfileViewModel.validateName,
                          onChanged: model.nameChanged,
                        ),
                        const SizedBox(height: 14),
                        const FieldLabel('Mobile number', required: true),
                        _PhoneField(
                          phone: model.phoneText,
                          // TODO: open the OTP flow for a new number.
                          onChange: () => ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                                  content: Text(
                                      'Change number: OTP flow goes here.'))),
                        ),
                        const FieldHint(
                            'You log in with this number. A new number needs an OTP.'),
                        const SizedBox(height: 14),
                        const FieldLabel('Email', optional: true),
                        TextFormField(
                          controller: model.emailController,
                          style: formText,
                          keyboardType: TextInputType.emailAddress,
                          decoration: formInput(
                              hint: 'you@example.com',
                              icon: Icons.mail_outline_rounded),
                          validator: EditProfileViewModel.validateEmail,
                        ),
                        const FieldHint('For bills and order updates.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.navyTint,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.shield_outlined,
                            size: 18, color: AppColors.navy),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                            'Your details are used for your orders and order updates.',
                            style:
                                TextStyle(fontSize: 11, color: AppColors.ink)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (!model.isLive)
                    const SampleNote(
                        'Name, number, email and photo are sample.'),
                ],
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: SaveBar(
        label: 'Save changes',
        onTap: model.saving
            ? null
            : () async {
                final messenger = ScaffoldMessenger.of(context);
                final error = await model.save();
                if (error == null) {
                  messenger.showSnackBar(
                      const SnackBar(content: Text('Profile saved')));
                } else if (error.isNotEmpty) {
                  messenger.showSnackBar(SnackBar(content: Text(error)));
                }
              },
      ),
    );
  }

  void _photoSheet(BuildContext context, EditProfileViewModel model) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: AppColors.navy),
              title: const Text('Take a photo', style: TextStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                model.pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.navy),
              title: const Text('Pick from gallery',
                  style: TextStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                model.pickPhoto(ImageSource.gallery);
              },
            ),
          ]),
        ),
      ),
    );
  }
}

/// Photo (or first letter) with a camera badge, then "Change photo | Remove".
class _Avatar extends StatelessWidget {
  const _Avatar({required this.model, required this.onPick});
  final EditProfileViewModel model;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final path = model.photoPath;
    return Column(children: [
      GestureDetector(
        onTap: onPick,
        child: SizedBox(
          width: 112,
          height: 112,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 104,
              height: 104,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFF6C890), width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: path != null
                    ? Image.file(File(path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity)
                    : Container(
                        color: AppColors.navy,
                        alignment: Alignment.center,
                        child: Text(model.initial,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700)),
                      ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.saffronDk,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2.5),
                ),
                child: const Icon(Icons.photo_camera_outlined,
                    size: 16, color: Colors.white),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton(
          onPressed: onPick,
          style: TextButton.styleFrom(foregroundColor: AppColors.navy),
          child: const Text('Change photo', style: TextStyle(fontSize: 13)),
        ),
        if (path != null) ...[
          Container(width: 1, height: 14, color: AppColors.line),
          TextButton(
            onPressed: model.removePhoto,
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFB3261E)),
            child: const Text('Remove', style: TextStyle(fontSize: 13)),
          ),
        ],
      ]),
      const Text('Take a photo or pick from gallery',
          style: TextStyle(fontSize: 10, color: AppColors.muted)),
    ]);
  }
}

/// Read-only phone with "✓ Verified" and "Change".
class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.phone, required this.onChange});
  final String phone;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(children: [
        const Icon(Icons.phone_outlined, size: 18, color: AppColors.saffronDk),
        const SizedBox(width: 12),
        Expanded(
          child: Text('+91 $phone',
              style: formText, overflow: TextOverflow.ellipsis),
        ),
        const Tag('Verified',
            icon: Icons.check_rounded,
            bg: AppColors.greenTint,
            fg: AppColors.greenText),
        TextButton(
          onPressed: onChange,
          style: TextButton.styleFrom(
              foregroundColor: AppColors.navy,
              padding: const EdgeInsets.symmetric(horizontal: 10)),
          child: const Text('Change', style: TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}
