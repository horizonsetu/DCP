import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One search suggestion: "Nehru Place" / "New Delhi, Delhi, India".
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.main,
    required this.secondary,
    required this.full,
  });

  final String placeId;
  final String main;
  final String secondary;
  final String full;

  factory PlaceSuggestion.fromJson(Map json) {
    String text(dynamic v) => v is Map ? (v['text'] ?? '').toString() : '';
    final f = json['structuredFormat'];
    final full = text(json['text']);
    final main = f is Map ? text(f['mainText']) : '';
    return PlaceSuggestion(
      placeId: (json['placeId'] ?? '').toString(),
      main: main.isEmpty ? full : main,
      secondary: f is Map ? text(f['secondaryText']) : '',
      full: full,
    );
  }
}

/// Search suggestions from Google Places API (New) Autocomplete.
///
/// Billing: Autocomplete requests (free monthly allowance, then per 1,000).
/// Keep a daily quota on "Places API (New)" in Google Cloud. When it runs
/// out Google answers 429 and the list just stays empty; keyboard search
/// (phone geocoder) still works.
///
/// The key is the Maps key from the manifest / Info.plist (read through the
/// "drycleanpe/maps" channel), sent with the app's package + SHA-1 or bundle
/// id so an app-restricted key is accepted. Enable "Places API (New)" and
/// tick it in the key's API restrictions.
class PlacesService {
  PlacesService._();
  static final PlacesService instance = PlacesService._();

  static const _channel = MethodChannel('drycleanpe/maps');
  static const _url = 'https://places.googleapis.com/v1/places:autocomplete';

  /// Tests only: answer requests without the network.
  @visibleForTesting
  static HttpClientAdapter? debugHttpAdapter;

  /// Tests only: headers instead of the platform channel.
  @visibleForTesting
  static Map<String, String>? debugHeaders;

  Map<String, String>? _headers;
  String? _session;

  /// Request headers, or null when no real key is set up.
  Future<Map<String, String>?> _authHeaders() async {
    if (debugHeaders != null) return debugHeaders;
    if (_headers != null) return _headers;
    try {
      final c = await _channel.invokeMapMethod<String, dynamic>('config');
      final key = c?['key']?.toString() ?? '';
      if (!key.startsWith('AIza')) return null; // placeholder, no key yet
      _headers = {
        'X-Goog-Api-Key': key,
        if (c?['androidPackage'] != null)
          'X-Android-Package': c!['androidPackage'].toString(),
        if (c?['androidCert'] != null)
          'X-Android-Cert': c!['androidCert'].toString(),
        if (c?['iosBundle'] != null)
          'X-Ios-Bundle-Identifier': c!['iosBundle'].toString(),
      };
      return _headers;
    } catch (_) {
      return null; // channel missing (tests / web)
    }
  }

  /// One token from the first letter typed until a place is chosen, so
  /// Google groups the requests of one search.
  String get _sessionToken => _session ??= _newToken();

  /// Call when a suggestion is chosen or the search is closed.
  void endSession() => _session = null;

  static String _newToken() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  /// Suggestions for [input] in India, closest to [lat]/[lng] first.
  /// Empty on any problem (no key, no internet, quota used up).
  Future<List<PlaceSuggestion>> autocomplete(String input,
      {double? lat, double? lng}) async {
    final q = input.trim();
    if (q.length < 3) return const [];
    final headers = await _authHeaders();
    if (headers == null) return const [];

    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {...headers, 'Content-Type': 'application/json'},
    ));
    if (debugHttpAdapter != null) dio.httpClientAdapter = debugHttpAdapter!;

    try {
      final res = await dio.post(_url, data: {
        'input': q,
        'sessionToken': _sessionToken,
        'includedRegionCodes': ['in'],
        'languageCode': 'en',
        if (lat != null && lng != null)
          'locationBias': {
            'circle': {
              'center': {'latitude': lat, 'longitude': lng},
              'radius': 50000.0, // metres
            },
          },
      });
      final list = (res.data is Map ? res.data['suggestions'] : null);
      if (list is! List) return const [];
      return [
        for (final s in list)
          if (s is Map && s['placePrediction'] is Map)
            PlaceSuggestion.fromJson(s['placePrediction'] as Map),
      ].where((s) => s.full.isNotEmpty).toList();
    } on DioException catch (e) {
      debugPrint('Places autocomplete failed: '
          '${e.response?.statusCode} ${e.response?.data ?? e.message}');
      return const [];
    }
  }
}
