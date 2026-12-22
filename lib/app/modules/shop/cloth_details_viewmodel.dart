import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stacked/stacked.dart';

/// Answers on the "add cloth" sheet for one piece.
/// "Don't know" (and "None" / "No issues") can't be combined with other options.
class ClothDetailsViewModel extends BaseViewModel {
  ClothDetailsViewModel(this.item);

  final ClothItem item;
  ClothQuestions get questions => item.questions;

  static const dontKnow = ClothQuestions.dontKnow;

  // Every section starts on "Don't know"; the customer changes what they know.
  final Set<String> pieces = {dontKnow};
  String? fabric = dontKnow;
  final Set<String> work = {dontKnow};
  final Set<String> issues = {dontKnow};
  final noteController = TextEditingController();

  /// Photo of the cloth (optional), taken with the camera or picked from the gallery.
  String? photoPath;
  final ImagePicker _picker = ImagePicker();

  bool get hasPieces => questions.pieces.isNotEmpty;
  bool get hasWork => questions.work.isNotEmpty;

  /// Every shown section needs an answer before the item can be added.
  bool get isComplete =>
      (!hasPieces || pieces.isNotEmpty) &&
      fabric != null &&
      (!hasWork || work.isNotEmpty) &&
      issues.isNotEmpty;

  void togglePiece(String option) => _toggle(pieces, option, const {dontKnow});

  void selectFabric(String option) {
    fabric = option;
    notifyListeners();
  }

  void toggleWork(String option) =>
      _toggle(work, option, const {dontKnow, 'None'});

  void toggleIssue(String option) =>
      _toggle(issues, option, const {dontKnow, 'No issues'});

  /// Multi-select; options in [exclusive] clear everything else (and are
  /// cleared when anything else is picked).
  void _toggle(Set<String> set, String option, Set<String> exclusive) {
    if (set.contains(option)) {
      set.remove(option);
    } else if (exclusive.contains(option)) {
      set
        ..clear()
        ..add(option);
    } else {
      set
        ..removeAll(exclusive)
        ..add(option);
    }
    notifyListeners();
  }

  void onNoteChanged() => notifyListeners();

  /// Opens the camera or gallery. Returns a message to show if it failed
  /// (e.g. permission denied), otherwise null.
  Future<String?> pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600, // keep uploads small
        imageQuality: 75,
      );
      if (file != null) {
        photoPath = file.path;
        notifyListeners();
      }
      return null;
    } on PlatformException catch (e) {
      debugPrint('pickPhoto failed: ${e.code} ${e.message}');
      return source == ImageSource.camera
          ? 'Could not open the camera. Allow camera access in Settings.'
          : 'Could not open your photos. Allow photo access in Settings.';
    }
  }

  void removePhoto() {
    photoPath = null;
    notifyListeners();
  }

  ClothDetails build() => ClothDetails(
        pieces: pieces.toList(),
        fabric: fabric!,
        work: work.toList(),
        issues: issues.toList(),
        note: noteController.text.trim(),
        photoPath: photoPath,
      );

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }
}
