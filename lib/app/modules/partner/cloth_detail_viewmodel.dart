import 'package:flutter_modular/flutter_modular.dart';
import 'package:stacked/stacked.dart';

import 'partner_state.dart';

/// Route arguments for AppRoutes.partnerCloth.
class PartnerClothArgs {
  const PartnerClothArgs(this.order, this.index, {this.markVerified = false});
  final PartnerOrder order;
  final int index;

  /// Opened from intake: going back counts as "checked".
  final bool markVerified;
}

/// P4 · One cloth: pickup + customer photos, what the customer said. View only.
class ClothDetailViewModel extends BaseViewModel {
  ClothDetailViewModel(this.args);
  final PartnerClothArgs args;

  PartnerOrder get order => args.order;
  PartnerPiece get piece => order.pieces[args.index];
  int get number => args.index + 1;

  void back() {
    if (args.markVerified) {
      piece.verified = true;
      PartnerState.instance.notifyListeners();
    }
    Modular.to.pop();
  }
}
