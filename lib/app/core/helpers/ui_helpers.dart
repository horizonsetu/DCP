import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:dio/dio.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Colors
const Color borderColor = Color(0x33212121);
const Color mediumBlackColor = Color(0xCC212121);
const Color subtleColor = Color(0xFFF8F8F8);
const Color blackHeighColor = Color(0xFF212121);

const BORDER_16_12 = EdgeInsets.fromLTRB(16, 12, 16, 12);
const BORDER_16_10 = EdgeInsets.fromLTRB(16, 10, 16, 10);
const BORDER_16 = EdgeInsets.all(16);
const BORDER_10 = EdgeInsets.all(10);

/// Shared UI helpers, ported from sp-flutter-new (UIHelper).
/// The API error-dialog rules are identical to the original.
class UIHelper {
  static Color get primaryColor => AppConfig.primaryColor;
  static Color get secondaryColor => AppConfig.secondaryColor;

  static const Widget verticalSpaceTiny = SizedBox(height: 4);
  static const Widget verticalSpaceSmall = SizedBox(height: 10);
  static const Widget verticalSpaceMedium = SizedBox(height: 20);
  static const Widget verticalSpaceLarge = SizedBox(height: 60);

  static const Widget horizontalSpaceTiny = SizedBox(width: 4);
  static const Widget horizontalSpaceSmall = SizedBox(width: 10);
  static const Widget horizontalSpaceMedium = SizedBox(width: 20);
  static const Widget horizontalSpaceLarge = SizedBox(width: 60);

  static OutlineInputBorder getInputBorder(double width,
      {double radius = 5, Color borderColor = Colors.transparent}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      borderSide: BorderSide(color: borderColor, width: width),
    );
  }

  /// Shows a critical security alert that cannot be dismissed by tapping outside.
  static Future showSecurityAlert(BuildContext context, String message) async {
    await showOkAlertDialog(
      context: context,
      title: '🛡️ Security Alert',
      message: message,
      barrierDismissible: false,
      onPopInvokedWithResult: (didPop, result) => Future.value(false),
    );
  }

  // Matches a 5xx status in Dio error messages:
  // Dio 4 / early Dio 5: "Http status error [500]"
  // Dio 5: "...the response has a status code of 500..."
  static final _serverErrorPattern =
      RegExp('(${AppConstants.STATUS_ERROR} \\[|status code of )5\\d\\d\\b');

  // Matches any 4xx/5xx status in Dio error messages.
  static final _statusErrorPattern =
      RegExp('(${AppConstants.STATUS_ERROR} \\[|status code of )\\d{3}\\b');

  // Substrings of error messages that mean the request never got a response
  // (no internet, DNS failure, timeouts). These are silent.
  static const _networkFailurePatterns = [
    'took longer than', // Dio 5 connect/send/receive timeouts
    'timed out',
    'timeout',
    'connection errored',
    'connection refused',
    'connection reset',
    'connection closed',
    'socketexception',
    'handshakeexception',
    'httpexception',
  ];

  // For API catch blocks: shows "Something went wrong" only when the server
  // returned a 5xx response. Any other Dio error (timeout, connection error,
  // 4xx, cancelled, bad certificate, unknown) is silent.
  static Future showApiErrorDialog(
      BuildContext? context, DioException e) async {
    final statusCode = e.response?.statusCode ?? 0;
    final isServerError = statusCode >= 500;
    if (!isServerError || context == null) {
      debugPrint(
          'Suppressed API error dialog: ${e.type} $statusCode ${e.message}');
      return;
    }
    await showOkAlertDialog(
        context: context,
        title: '',
        message: AppConstants.SOMETHING_WENT_WRONG_API,
        onPopInvokedWithResult: (didPop, result) => Future.value(false));
  }

  static Future showOkAlertDialogHelper(
      BuildContext context, String title, String message) async {
    if (!message.contains('DioError') && message.trim().isNotEmpty) {
      if (_networkFailurePatterns.any(message.toLowerCase().contains)) {
        debugPrint('Suppressed network error dialog: $message');
        return;
      }
      message = message.toLowerCase().contains(AppConstants.NETWORK)
          ? AppConstants.CHECK_INTERNET_CONNECTION
          : message;
      final lower = message.toLowerCase();
      if (_serverErrorPattern.hasMatch(lower)) {
        // Server returned a 5xx status.
        message = AppConstants.SOMETHING_WENT_WRONG;
      } else if (_statusErrorPattern.hasMatch(lower)) {
        // 4xx or other non-5xx status — silent.
        debugPrint('Suppressed status error dialog: $message');
        return;
      } else if (lower.contains(AppConstants.EXCEPTION)) {
        // Non-API exception (parsing, null access, etc.) — not useful to the user.
        debugPrint('Suppressed error dialog: $message');
        return;
      }

      // Only one "check internet" popup on screen at a time.
      final isNoInternet = message == AppConstants.CHECK_INTERNET_CONNECTION;
      if (isNoInternet) {
        if (_isShowingNoInternetDialog) return;
        _isShowingNoInternetDialog = true;
      }
      try {
        await showOkAlertDialog(
            context: context,
            title: title,
            message: message,
            onPopInvokedWithResult: (didPop, result) => Future.value(false));
      } finally {
        if (isNoInternet) _isShowingNoInternetDialog = false;
      }
    }
  }

  static bool _isShowingNoInternetDialog = false;

  /// Shows the body-level `message` when `statusCode` is not "200".
  static void showApiErrorMessage(BuildContext context, dynamic response) {
    if (response is Map &&
        response['statusCode']?.toString() != AppConstants.SUCCESS_CODE) {
      showOkAlertDialogHelper(
          context, '', (response['message'] ?? '').toString());
    }
  }

  static Future<String> appName() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.appName;
  }
}
