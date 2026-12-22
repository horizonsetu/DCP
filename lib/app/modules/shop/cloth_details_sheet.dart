import 'package:dryclean_pe_customer/app/components/common.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/theme/app_theme.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stacked/stacked.dart';

import 'cloth_details_viewmodel.dart';

/// Opens the "add cloth" sheet. Returns the answers, or null if closed.
Future<ClothDetails?> showClothDetailsSheet(
    BuildContext context, ClothItem item) {
  return showModalBottomSheet<ClothDetails>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ClothDetailsSheet(item: item),
  );
}

/// Pieces · Fabric · Work on it · Any issues? · Note or photo → "Add item · ₹650".
class ClothDetailsSheet extends StatelessWidget {
  const ClothDetailsSheet({super.key, required this.item});
  final ClothItem item;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ClothDetailsViewModel>.reactive(
      viewModelBuilder: () => ClothDetailsViewModel(item),
      builder: (context, model, child) => _build(context, model),
    );
  }

  /// "Add a photo" popup → Camera or Gallery → picked photo shows in the box.
  Future<void> _addPhoto(
      BuildContext context, ClothDetailsViewModel model) async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (_) => const _PhotoSourceDialog(),
    );
    if (source == null) return;
    final message = await model.pickPhoto(source);
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _build(BuildContext context, ClothDetailsViewModel model) {
    final q = model.questions;
    const dk = ClothDetailsViewModel.dontKnow;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        // Lift the sheet above the keyboard while typing the note.
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(item: item, onClose: () => Navigator.of(context).pop()),
            const Divider(),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  const _HelpBox(),
                  if (model.hasPieces)
                    _Section(
                      title: 'Pieces',
                      hint: 'tap all that are in the bag',
                      options: [dk, ...q.pieces],
                      isSelected: model.pieces.contains,
                      onTap: model.togglePiece,
                    ),
                  _Section(
                    title: 'Fabric',
                    hint: 'not sure? tap Don\u2019t know',
                    options: [dk, ...q.fabrics],
                    isSelected: (o) => model.fabric == o,
                    onTap: model.selectFabric,
                  ),
                  if (model.hasWork)
                    _Section(
                      title: 'Work on it',
                      hint: 'not sure? tap Don\u2019t know',
                      options: [dk, ...q.work],
                      isSelected: model.work.contains,
                      onTap: model.toggleWork,
                    ),
                  _Section(
                    title: 'Any issues?',
                    hint: 'not sure? tap Don\u2019t know',
                    options: [dk, ...q.issues],
                    isSelected: model.issues.contains,
                    onTap: model.toggleIssue,
                  ),
                  const SizedBox(height: 16),
                  const Text.rich(TextSpan(children: [
                    TextSpan(
                        text: 'Note or photo ',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: 'optional',
                        style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ])),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: model.noteController,
                          maxLines: 3,
                          minLines: 3,
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Haldi stain on dupatta corner',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      model.photoPath == null
                          ? _AddPhotoBox(onTap: () => _addPhoto(context, model))
                          : _PhotoThumb(
                              path: model.photoPath!,
                              onTap: () => _addPhoto(context, model),
                              onRemove: model.removePhoto,
                            ),
                    ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: model.isComplete
                      ? () => Navigator.of(context).pop(model.build())
                      : null,
                  icon: const Icon(Icons.add_rounded, color: AppColors.saffron),
                  label: Text('Add item · ${rupees(item.pricePerPiece)}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item, required this.onClose});
  final ClothItem item;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
      child: Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.saffronTint,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Image.asset(item.iconAsset, width: 36, height: 36),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: rupees(item.pricePerPiece),
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
                TextSpan(
                    text: '  /  ${item.unit}',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ])),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 10,
                  offset: Offset(0, 2)),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onClose,
              child: const Icon(Icons.close_rounded, color: AppColors.ink),
            ),
          ),
        ),
      ]),
    );
  }
}

class _HelpBox extends StatelessWidget {
  const _HelpBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.saffronTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.auto_awesome_outlined,
              size: 18, color: AppColors.saffronDk),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12, color: AppColors.ink, height: 1.4),
              children: [
                TextSpan(
                    text: 'Answer each part marked * ',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(
                    text:
                        'to add this cloth. Not sure? Tap \u201cDon\u2019t know\u201d. '
                        'The pickup rider checks every cloth at pickup.'),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

/// "Fabric *  not sure? tap Don't know" + a wrap of option pills.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.hint,
    required this.options,
    required this.isSelected,
    required this.onTap,
  });
  final String title;
  final String hint;
  final List<String> options;
  final bool Function(String) isSelected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(TextSpan(children: [
            TextSpan(
                text: title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const TextSpan(
                text: ' *  ',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC62828))),
            TextSpan(
                text: hint,
                style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ])),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                _OptionPill(
                    label: o, selected: isSelected(o), onTap: () => onTap(o)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: selected ? AppColors.navy : AppColors.line, width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (selected) ...[
            const Icon(Icons.check_rounded, size: 16, color: AppColors.saffron),
            const SizedBox(width: 6),
          ],
          Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.white : AppColors.ink,
              )),
        ]),
      ),
    );
  }
}

/// Popup: "Add a photo" with Camera and Gallery.
class _PhotoSourceDialog extends StatelessWidget {
  const _PhotoSourceDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add a photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Show stains or damage so the shop knows before pickup.',
                style: TextStyle(fontSize: 11, color: AppColors.muted)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: _SourceOption(
                  icon: Icons.photo_camera_outlined,
                  label: 'Camera',
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SourceOption(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
              ),
            ]),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.saffronTint,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                  color: AppColors.white, shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.saffronDk, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ]),
        ),
      ),
    );
  }
}

/// Picked photo with a small ✕ to remove it. Tap the photo to change it.
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb(
      {required this.path, required this.onTap, required this.onRemove});
  final String path;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 88,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(File(path), fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: const Icon(Icons.close_rounded,
                  size: 14, color: AppColors.white),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Dashed saffron box with a camera icon and "Add".
class _AddPhotoBox extends StatelessWidget {
  const _AddPhotoBox({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(),
        child: Container(
          width: 84,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.saffronTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_camera_outlined,
                  size: 20, color: AppColors.saffronDk),
              SizedBox(height: 4),
              Text('Add',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.saffronDk)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.saffronDk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
