import 'package:dryclean_pe_customer/app/components/page_widgets.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';

import 'edit_address_viewmodel.dart';
import 'saved_addresses_view.dart' show addressStyle;
import 'saved_addresses_viewmodel.dart';

/// Saved addresses → Add new / Edit. Opened as its own page, so no bottom tabs.
class EditAddressView extends StatelessWidget {
  const EditAddressView({super.key, this.args});
  final EditAddressArgs? args;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<EditAddressViewModel>.reactive(
      viewModelBuilder: () => EditAddressViewModel(args),
      builder: (context, model, child) => _build(context, model),
    );
  }

  Widget _build(BuildContext context, EditAddressViewModel model) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          PageHeader(
            title: model.isNew ? 'Add address' : 'Edit address',
            subtitle: '${model.type.label} · fields with * are needed',
            onBack: model.back,
          ),
          Expanded(
            child: Form(
              key: model.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: MapPreview(
                      height: 150,
                      child: Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 2,
                        shadowColor: const Color(0x33000000),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: model.changeOnMap,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.location_on_outlined,
                                  size: 16, color: AppColors.saffronDk),
                              SizedBox(width: 6),
                              Text('Change on map',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.navy)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ShadowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.location_on_outlined,
                              size: 16, color: AppColors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(model.locality,
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.muted)),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _row(
                          _field('Flat / house no.', model.flat,
                              required: true, hint: 'Flat 12, 2nd floor'),
                          _field('Building', model.building,
                              hint: 'Building name'),
                        ),
                        const SizedBox(height: 12),
                        _field('Landmark', model.landmark,
                            hint: 'Near park gate'),
                        const SizedBox(height: 12),
                        _row(
                          _field('Contact name', model.contactName,
                              required: true, hint: 'Name'),
                          _field('Mobile', model.mobile,
                              required: true,
                              hint: '10 digits',
                              keyboard: TextInputType.phone,
                              validator: EditAddressViewModel.validateMobile,
                              formatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9 ]')),
                                LengthLimitingTextInputFormatter(11),
                              ]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text('Save as',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  Row(children: [
                    for (final t in AddressType.values) ...[
                      if (t != AddressType.values.first)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _TypeButton(
                          type: t,
                          selected: model.type == t,
                          onTap: () => model.setType(t),
                        ),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 12),
                  ShadowCard(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                    child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: model.makeDefault,
                      onChanged:
                          model.defaultLocked ? null : model.setMakeDefault,
                      title: const Text('Make this my default address',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          model.defaultLocked
                              ? 'Pickups use this address unless you choose another'
                              : 'Used for pickup and delivery by default',
                          style: const TextStyle(
                              fontSize: 10.5, color: AppColors.muted)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: SaveBar(
        label: 'Save address',
        onTap: () async {
          if (model.isBusy) return; // already saving
          final messenger = ScaffoldMessenger.of(context);
          final error = await model.save();
          if (error == '') return; // form shows the field errors
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(error ?? 'Address saved')));
        },
      ),
    );
  }

  Widget _row(Widget a, Widget b) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b)
        ],
      );

  Widget _field(
    String label,
    TextEditingController controller, {
    bool required = false,
    String? hint,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FieldLabel(label, required: required),
      TextFormField(
        controller: controller,
        style: formText,
        keyboardType: keyboard,
        inputFormatters: formatters,
        textCapitalization: keyboard == null
            ? TextCapitalization.words
            : TextCapitalization.none,
        textInputAction: TextInputAction.next,
        decoration: formInput(hint: hint),
        validator:
            validator ?? (required ? EditAddressViewModel.required : null),
      ),
    ]);
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton(
      {required this.type, required this.selected, required this.onTap});
  final AddressType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, _, color) = addressStyle(type);
    return Material(
      color: selected ? AppColors.navy : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? AppColors.navy : AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon,
                size: 16,
                color: selected
                    ? AppColors.saffron
                    : (type == AddressType.home ? AppColors.navy : color)),
            const SizedBox(width: 6),
            Text(type.label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.ink)),
          ]),
        ),
      ),
    );
  }
}
