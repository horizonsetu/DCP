// Class to interact with REST Services
//
// Same structure as ApiServices in sp-flutter-new:
//  * one Dio client configured by apiConfig() before every call
//  * `Token` header read from secure storage (skip it with
//    `Options(extra: {'endpoint': 'access_token'})` for login calls)
//  * blocks requests when offline and shows the "check internet" popup
//  * shows ApiLoader while a call runs (skip: `extra: {'loader': false}`)
//  * parses string bodies to JSON, checks the body-level `statusCode`
//  * session expired (body codes / HTTP 401) → token cleared → login screen
//  * every call: try { await apiConfig(); post; return data }
//                on DioException { UIHelper.showApiErrorDialog; return {} }
import 'dart:async';
import 'dart:convert';

import 'package:cache_manager/cache_manager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/app_routes.dart';
import 'package:dryclean_pe_customer/app/core/constants/cache_preference_constants.dart';
import 'package:dryclean_pe_customer/app/core/constants/secure_storage_constants.dart';
import 'package:dryclean_pe_customer/app/core/helpers/api_loader.dart';
import 'package:dryclean_pe_customer/app/core/helpers/ui_helpers.dart';
import 'package:dryclean_pe_customer/app/core/model/auth_models.dart';
import 'package:dryclean_pe_customer/app/core/model/home_models.dart';
import 'package:dryclean_pe_customer/app/core/model/models.dart';
import 'package:dryclean_pe_customer/app/core/model/profile_models.dart';
import 'package:dryclean_pe_customer/app/core/services/preferences_services.dart';
import 'package:dryclean_pe_customer/app/core/services/secure_storage_services.dart';
import 'package:dryclean_pe_customer/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

final BASE_URL = AppConfig.baseUrl;
final endPoint = '${AppConfig.baseUrl}${AppConfig.apiPath}';

class ApiServices {
  static bool isInternetConnectionAvailable = true;
  static StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  Dio client = Dio();
  String token = '';

  /// Tests only: answer requests without the network.
  @visibleForTesting
  static HttpClientAdapter? debugHttpAdapter;

  static BuildContext? _m_context;

  /// Context for API popups. The one saved at splash goes stale once splash
  /// closes, so fall back to the navigator's context.
  static BuildContext? get m_context {
    final saved = _m_context;
    if (saved != null && saved.mounted) return saved;
    try {
      return Modular.routerDelegate.navigatorKey.currentContext;
    } catch (_) {
      return null;
    }
  }

  static set m_context(BuildContext? context) => _m_context = context;

  ApiServices();

  // ---------------------------------------------------------------------------
  // Client setup
  // ---------------------------------------------------------------------------

  Future<void> apiConfig() async {
    client = Dio();
    client.options.baseUrl = endPoint;
    client.options.headers['content-type'] = 'application/json';
    // Laravel: answer errors as JSON (not an HTML page / redirect).
    client.options.headers['Accept'] = 'application/json';
    client.options.connectTimeout = const Duration(seconds: 30);
    client.options.receiveTimeout = const Duration(seconds: 60);
    if (debugHttpAdapter != null) client.httpClientAdapter = debugHttpAdapter!;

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
          if (token.isNotEmpty) {
            request.headers['Authorization'] = 'Bearer $token';
          }
        } catch (_) {}
      }
      if (isInternetConnectionAvailable) {
        if (request.extra['loader'] != false) {
          request.extra[_loaderShown] = true;
          ApiLoader.show();
        }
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
      _hideLoader(response.requestOptions);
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
        final hasBodyStatus = responseObj.containsKey('statusCode') ||
            responseObj.containsKey('status_code') ||
            responseObj.containsKey('status');
        final httpOk = (response.statusCode ?? 0) >= 200 &&
            (response.statusCode ?? 0) < 300;
        final bool isSuccessResponse = (!hasBodyStatus && httpOk) ||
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
      _hideLoader(err.requestOptions);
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

  static const _loaderShown = '_loaderShown';

  /// Hides the loader once per call (response or error, whichever comes).
  static void _hideLoader(RequestOptions request) {
    if (request.extra.remove(_loaderShown) == true) ApiLoader.hide();
  }

  static Future<void> _onSessionExpired() async {
    try {
      final storage = Modular.get<SecureStorageServices>();
      await storage.deleteValue(SecureStorageConstants.token);
      await storage.deleteValue(SecureStorageConstants.role);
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

  /// POST /auth/otp/send  {"phone": "9811155501", "role": "customer"}
  /// Success is the HTTP status (2xx); the body has no `statusCode`.
  Future<OtpSendResult> sendLoginOtp(String phone,
      {String role = 'customer'}) async {
    try {
      await apiConfig();
      final respons = await client.post('$endPoint/auth/otp/send',
          data: {'phone': phone, 'role': role},
          options: Options(extra: {'endpoint': 'access_token'}));
      final data = respons.data;
      return OtpSendResult.fromJson(data is Map ? data : const {});
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return OtpSendResult(ok: false, message: errorMessage(e));
    }
  }

  /// Message for the user from a failed call: the server's `message`
  /// (4xx such as invalid number / too many requests), else a generic one.
  static String errorMessage(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode ?? 0;
    if (data is Map && status < 500) {
      for (final key in ['message', 'error', 'detail']) {
        final v = data[key];
        if (v != null && v.toString().trim().isNotEmpty) return v.toString();
      }
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return AppConstants.CHECK_INTERNET_CONNECTION;
    }
    return AppConstants.SOMETHING_WENT_WRONG;
  }

  /// POST /auth/otp/verify  {"phone", "role", "otp", "fcm_token"}
  /// On success saves the token, role and user so the next launch skips login.
  Future<OtpVerifyResult> verifyLoginOtp(String phone, String otp,
      {String role = 'customer'}) async {
    try {
      final deviceToken = await getDeviceToken();
      await apiConfig();
      final respons = await client.post('$endPoint/auth/otp/verify',
          data: {
            'phone': phone,
            'role': role,
            'otp': otp,
            // Optional: only a real push token (FCM is not added yet).
            if (deviceToken != AppConstants.deviceTokenPlaceholder)
              'fcm_token': deviceToken,
          },
          options: Options(extra: {'endpoint': 'access_token'}));
      final data = respons.data;
      final result = OtpVerifyResult.fromJson(data is Map ? data : const {});
      if (result.token.isEmpty) {
        return const OtpVerifyResult(
            ok: false, message: AppConstants.SOMETHING_WENT_WRONG);
      }
      await saveSession(result, fallbackRole: role);
      return result;
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return OtpVerifyResult(ok: false, message: errorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Customer home (Bearer token added by apiConfig)
  // ---------------------------------------------------------------------------

  /// GET /customer/home: default address, banners, cloth types and shops.
  /// [quiet]: no full-screen loader (pull to refresh shows its own).
  Future<({HomeData? data, String? error})> getHome(
      {bool quiet = false}) async {
    try {
      await apiConfig();
      final respons = await client.get('$endPoint/customer/home',
          options: Options(extra: {if (quiet) 'loader': false}));
      final body = respons.data;
      if (body is! Map) {
        return (data: null, error: AppConstants.SOMETHING_WENT_WRONG);
      }
      return (data: HomeData.fromJson(body), error: null);
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (data: null, error: errorMessage(e));
    }
  }

  /// GET /customer/profile: name, phone, email, avatar and the 3 counts.
  /// [quiet]: no full-screen loader (e.g. coming back to the tab).
  Future<({CustomerProfile? profile, String? error})> getProfile(
      {bool quiet = false}) async {
    try {
      await apiConfig();
      final respons = await client.get('$endPoint/customer/profile',
          options: Options(extra: {if (quiet) 'loader': false}));
      final body = respons.data;
      if (body is! Map) {
        return (profile: null, error: AppConstants.SOMETHING_WENT_WRONG);
      }
      // Either the profile itself or wrapped in "data".
      final json = body['data'] is Map ? body['data'] as Map : body;
      return (profile: CustomerProfile.fromJson(json), error: null);
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (profile: null, error: errorMessage(e));
    }
  }

  /// PUT /customer/profile  {"name": "...", "email": "..." (null = none)}.
  /// Answers with the saved profile (no "stats").
  Future<({CustomerProfile? profile, String? error})> updateProfile(
      {required String name, required String email}) async {
    try {
      await apiConfig();
      final respons = await client.put('$endPoint/customer/profile',
          data: {'name': name, 'email': email.isEmpty ? null : email});
      final body = respons.data;
      if (body is! Map) {
        return (profile: null, error: AppConstants.SOMETHING_WENT_WRONG);
      }
      final json = body['data'] is Map ? body['data'] as Map : body;
      return (profile: CustomerProfile.fromJson(json), error: null);
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (profile: null, error: errorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Customer addresses (Bearer token added by apiConfig)
  // ---------------------------------------------------------------------------

  /// GET /customer/addresses → {"data": [address, ...]}.
  /// [quiet]: no full-screen loader (pull to refresh, list already shown).
  Future<({List<Address>? addresses, String? error})> getAddresses(
      {bool quiet = false}) async {
    try {
      await apiConfig();
      final respons = await client.get('$endPoint/customer/addresses',
          options: Options(extra: {if (quiet) 'loader': false}));
      final body = respons.data;
      final list = body is Map ? body['data'] : body;
      if (list is! List) {
        return (addresses: null, error: AppConstants.SOMETHING_WENT_WRONG);
      }
      return (
        addresses: [
          for (final a in list)
            if (a is Map) Address.fromApiJson(a),
        ],
        error: null,
      );
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (addresses: null, error: errorMessage(e));
    }
  }

  /// DELETE /customer/addresses/{id}.
  /// 200 {"message": "Address deleted"} (any 2xx = deleted).
  /// Returns whether it was deleted and the message to show.
  Future<({bool ok, String message})> deleteAddress(String id) async {
    try {
      await apiConfig();
      final respons = await client.delete('$endPoint/customer/addresses/$id');
      final body = respons.data;
      final message = body is Map ? body['message']?.toString().trim() : null;
      return (
        ok: true,
        message:
            (message == null || message.isEmpty) ? 'Address deleted' : message,
      );
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (ok: false, message: errorMessage(e));
    }
  }

  /// POST /customer/addresses  (body: [Address.toApiJson]).
  /// 201 Created → the body is the saved address: {"id": 2, "label": ...}.
  /// Returns the saved address (with the server's id), or the error message.
  Future<({Address? address, String? error})> addAddress(Address address) =>
      _sendAddress(address, update: false);

  /// PUT /customer/addresses/{id}: same body as [addAddress]. Returns the
  /// saved address (fields missing in the answer are kept from [address]).
  Future<({Address? address, String? error})> updateAddress(Address address) =>
      _sendAddress(address, update: true);

  Future<({Address? address, String? error})> _sendAddress(Address address,
      {required bool update}) async {
    try {
      await apiConfig();
      final url = '$endPoint/customer/addresses';
      final respons = update
          ? await client.put('$url/${address.id}', data: address.toApiJson())
          : await client.post(url, data: address.toApiJson());
      final body = respons.data;
      // The body is the address; inside data / address only as a fallback.
      Map? json;
      if (body is Map) {
        if (body.containsKey('id')) {
          json = body;
        } else {
          for (final key in ['data', 'address']) {
            if (body[key] is Map) json = body[key] as Map;
          }
          json ??= body;
        }
      }
      final saved =
          json == null ? address : Address.fromApiJson(json, fallback: address);
      return (address: saved, error: null);
    } on DioException catch (e) {
      debugPrint(e.toString());
      UIHelper.showApiErrorDialog(m_context, e); // 5xx only
      return (address: null, error: errorMessage(e));
    }
  }

  /// Keeps the login: token + role in secure storage, user in the
  /// encrypted cache (read back at splash).
  static Future<void> saveSession(OtpVerifyResult r,
      {required String fallbackRole}) async {
    final storage = Modular.get<SecureStorageServices>();
    await storage.writeValue(SecureStorageConstants.token, r.token);
    await storage.writeValue(
        SecureStorageConstants.role, r.role.isNotEmpty ? r.role : fallbackRole);
    final prefs = Modular.get<PreferencesServices>();
    prefs.appUserDetail = r.user?.toJson() ?? {};
    try {
      await prefs.writeUserDetailsInfo(prefs.appUserDetail);
    } catch (e) {
      // Only the cached profile is lost; the login itself is saved.
      debugPrint('Could not cache user: $e');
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
