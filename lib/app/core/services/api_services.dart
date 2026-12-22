// Class to interact with REST Services
//
// Same structure as ApiServices in sp-flutter-new:
//  * one Dio client configured by apiConfig() before every call
//  * `Token` header read from secure storage (skip it with
//    `Options(extra: {'endpoint': 'access_token'})` for login calls)
//  * blocks requests when offline and shows the "check internet" popup
//  * parses string bodies to JSON, checks the body-level `statusCode`
//  * session expired (body codes / HTTP 401) → token cleared → login screen
//  * every call: try { await apiConfig(); post; return data }
//                on DioException { UIHelper.showApiErrorDialog; return {} }
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cache_manager/cache_manager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/constants/cache_preference_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/secure_storage_constants.dart';
import 'package:dryclean_pe_customer/app/core/helpers/ui_helpers.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:package_info_plus/package_info_plus.dart';

final BASE_URL = AppConfig.baseUrl;
final endPoint = '${AppConfig.baseUrl}${AppConfig.apiPath}';

class ApiServices {
  static bool isInternetConnectionAvailable = true;
  static StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  Dio client = Dio();
  String token = '';

  static BuildContext? _m_context;
  static BuildContext? get m_context =>
      _m_context ?? Modular.routerDelegate.navigatorKey.currentContext;
  static set m_context(BuildContext? context) => _m_context = context;

  ApiServices();

  // ---------------------------------------------------------------------------
  // Client setup
  // ---------------------------------------------------------------------------

  Future<void> apiConfig() async {
    client = Dio();
    client.options.baseUrl = endPoint;
    client.options.headers['content-type'] = 'application/json';
    client.options.connectTimeout = const Duration(seconds: 30);
    client.options.receiveTimeout = const Duration(seconds: 60);

    // SSL pinning: same (disabled) hook as sp-flutter-new. Enable once the
    // DCP API host and its SPKI pin are known.
    // client.httpClientAdapter = IOHttpClientAdapter(
    //   validateCertificate: (X509Certificate? cert, String host, int port) { ... },
    // );

    client.interceptors
        .add(InterceptorsWrapper(onRequest: (request, handler) async {
      final context = m_context;

      if (request.extra['endpoint'] == null) {
        try {
          token = await Modular.get<SecureStorageServices>()
                  .readValue(SecureStorageConstants.token) ??
              '';
          request.headers['Token'] = token;
        } catch (_) {}
      }
      if (isInternetConnectionAvailable) {
        return handler.next(request);
      } else {
        if (context != null && context.mounted) {
          // UIHelper keeps only one "check internet" popup open at a time.
          await UIHelper.showOkAlertDialogHelper(
              context, 'Internet', AppConstants.CHECK_INTERNET_CONNECTION);
        }
        // Fail the request so the caller's await completes (loaders stop).
        return handler.reject(DioException(
            requestOptions: request,
            type: DioExceptionType.connectionError,
            message: 'No internet connection'));
      }
    }, onResponse: (response, handler) async {
      dynamic responseObj = {};
      if (response.data is String) {
        try {
          responseObj = jsonDecode(response.data.toString());
        } catch (e) {
          debugPrint(e.toString());
        }
      } else {
        responseObj = response.data;
      }

      if (responseObj is Map) {
        final String statusCodeStr = responseObj['statusCode'].toString();
        // Different endpoints may signal success differently — `statusCode`,
        // `status_code`, or `status: "success"`.
        final bool isSuccessResponse =
            statusCodeStr == AppConstants.SUCCESS_CODE ||
                responseObj['status_code']?.toString() ==
                    AppConstants.SUCCESS_CODE ||
                responseObj['status']?.toString().toLowerCase() == 'success';
        if (!isSuccessResponse) {
          _logApiFailure(
            url: response.requestOptions.uri.toString(),
            method: response.requestOptions.method,
            statusCode: statusCodeStr,
            responseBody: responseObj.toString(),
          );
        }
        if (AppConstants.SESSION_EXPIRED_CODES.contains(statusCodeStr)) {
          debugPrint(responseObj['message']?.toString());
          await _onSessionExpired();
          return handler.reject(DioException(
              requestOptions: response.requestOptions,
              response: response,
              message: responseObj['message']?.toString()));
        }
      }
      response.data = responseObj;
      return handler.next(response);
    }, onError: (err, handler) async {
      _logApiFailure(
        url: err.requestOptions.uri.toString(),
        method: err.requestOptions.method,
        statusCode: err.response?.statusCode?.toString() ?? 'no response',
        responseBody: err.response?.data?.toString() ?? err.message ?? '',
      );
      if (err.response?.statusCode == 401) {
        await _onSessionExpired();
      }
      return handler.reject(err);
    }));

    // Prints are silenced in release by the zone in main.dart.
    client.interceptors.add(LogInterceptor(
        responseBody: true,
        responseHeader: true,
        requestHeader: true,
        requestBody: true));
  }

  static Future<void> _onSessionExpired() async {
    try {
      await Modular.get<SecureStorageServices>()
          .deleteValue(SecureStorageConstants.token);
      Modular.get<PreferencesServices>().clear();
    } catch (_) {}
    Modular.to.navigate(AppRoutes.login);
  }

  /// Hook for failed calls. sp-flutter-new sends these to Crashlytics;
  /// plug Crashlytics in here once Firebase is added to DCP.
  static void _logApiFailure({
    required String url,
    required String method,
    required String statusCode,
    required String responseBody,
  }) {
    final body = responseBody.length > 1000
        ? responseBody.substring(0, 1000)
        : responseBody;
    debugPrint('API failed: $method $url (status: $statusCode) $body');
  }

  /// Call once from the first screen (splash). Keeps
  /// [isInternetConnectionAvailable] up to date.
  static Future checkConnectivity(BuildContext context) async {
    m_context = context;
    final connectivity = Connectivity();
    try {
      _update(await connectivity.checkConnectivity());
    } catch (_) {}
    _connectivitySub ??= connectivity.onConnectivityChanged.listen(_update);
  }

  static void _update(List<ConnectivityResult> results) {
    isInternetConnectionAvailable =
        results.any((r) => r != ConnectivityResult.none);
  }

  /// Push token sent with login. Returns the cached token, or the
  /// placeholder until push notifications (FCM) are added.
  static Future<String> getDeviceToken() async {
    try {
      final cached =
          await ReadCache.getString(key: CachePreferenceConstants.deviceToken);
      if (cached != null && cached.toString().isNotEmpty) {
        return cached.toString();
      }
    } catch (_) {}
    return AppConstants.deviceTokenPlaceholder;
  }

  // ---------------------------------------------------------------------------
  // Auth
  // TODO: endpoint paths and fields are placeholders — match them to the
  // DCP backend contract.
  // ---------------------------------------------------------------------------

  Future<dynamic> sendLoginOtp(String mobile,
      {String role = 'customer'}) async {
    try {
      await apiConfig();
      var respons = await client.post('$endPoint/auth/send-otp',
          data: {'mobile': mobile, 'role': role},
          options: Options(extra: {'endpoint': 'access_token'}));
      return respons.data;
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e);
      return {};
    }
  }

  Future<dynamic> verifyLoginOtp(String mobile, String otp,
      {String role = 'customer'}) async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    try {
      final deviceToken = await getDeviceToken();
      await apiConfig();
      var respons = await client.post('$endPoint/auth/verify-otp',
          data: {
            'mobile': mobile,
            'otp': otp,
            'role': role,
            'app_version': packageInfo.version,
            'device_token': deviceToken,
            'login_via': Platform.isAndroid ? 0 : 1,
          },
          options: Options(extra: {'endpoint': 'access_token'}));
      final data = respons.data;
      if (data is Map &&
          data['statusCode']?.toString() == AppConstants.SUCCESS_CODE) {
        final newToken = data['response']?['token']?.toString() ?? '';
        if (newToken.isNotEmpty) {
          await Modular.get<SecureStorageServices>()
              .writeValue(SecureStorageConstants.token, newToken);
        }
      }
      return data;
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e);
      return {};
    }
  }

  Future<dynamic> getUserInfo([dynamic postParams = const {}]) async {
    try {
      await apiConfig();
      var respons =
          await client.post('$endPoint/user/profile', data: postParams);
      final data = respons.data;
      if (data is Map &&
          data['statusCode']?.toString() == AppConstants.SUCCESS_CODE) {
        final prefs = Modular.get<PreferencesServices>();
        prefs.appUserDetail = data['response'] ?? {};
        await prefs.writeUserDetailsInfo(prefs.appUserDetail);
      }
      return data;
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e);
      return {};
    }
  }
}
