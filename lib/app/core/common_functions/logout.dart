import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/constants/secure_storage_constants.dart';
import 'package:dryclean_pe_customer/app/core/helpers/app_utils.dart';
import 'package:dryclean_pe_customer/app/core/services/catalog_state.dart';
import 'package:dryclean_pe_customer/app/core/services/app_state.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// Asks for confirmation, then clears the token + cached user data and
/// returns to login. Returns "ok" if the user logged out, "" otherwise.
Future<String> logout(BuildContext context) async {
  OkCancelResult result = await showOkCancelAlertDialog(
    context: context,
    title: 'Are you sure?',
    message: 'Want to logout?',
  );
  if (result != OkCancelResult.ok) return '';

  await clearSession();
  return 'ok';
}

/// Clears the token + cached user data and returns to login (no dialog).
/// Also used after the account is deleted.
Future<void> clearSession() async {
  await clearSavedLogin();
  AppUtils().deleteCacheOfApp();
  Modular.to.navigate(AppRoutes.login);
}

/// Removes the saved token, role and cached user (no navigation).
Future<void> clearSavedLogin() async {
  final storage = Modular.get<SecureStorageServices>();
  await storage.deleteValue(SecureStorageConstants.token);
  await storage.deleteValue(SecureStorageConstants.role);
  Modular.get<PreferencesServices>().clear();
  CatalogState.instance.reset(); // the next user's home loads fresh
  AppState.instance.resetProfile();
}
