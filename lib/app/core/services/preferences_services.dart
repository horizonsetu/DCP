import 'dart:convert';

import 'package:cache_manager/cache_manager.dart';
import 'package:dryclean_pe_customer/app/core/constants/cache_preference_constants.dart';

import 'encryption_service.dart';

/// In-memory user state + encrypted local cache of the user's details.
/// Same read/write logic as PreferencesServices in sp-flutter-new
/// (AES via EncryptionService, Base64 fallback).
class PreferencesServices {
  dynamic appUserDetail = {};
  dynamic userInfo = {};

  Future writeUserDetailsInfo(dynamic info) async {
    await _writeEncrypted(CachePreferenceConstants.user_info_detail, info);
  }

  Future writeUserInfo(dynamic info) async {
    await _writeEncrypted(CachePreferenceConstants.info_user, info);
  }

  Future<dynamic> readUserDetailsInfo() =>
      readUserInfo(CachePreferenceConstants.user_info_detail);

  Future _writeEncrypted(String key, dynamic info) async {
    final jsonString = jsonEncode(info);
    try {
      await EncryptionService.instance.init();
      if (EncryptionService.instance.isAvailable) {
        await WriteCache.setString(
            key: key, value: EncryptionService.instance.encrypt(jsonString));
        return;
      }
    } catch (_) {}
    // Fallback: Base64 if encryption unavailable
    await WriteCache.setString(
        key: key, value: base64Encode(utf8.encode(jsonString)));
  }

  Future<dynamic> readUserInfo(String key) async {
    String stored = '';
    try {
      stored = await ReadCache.getString(key: key) ?? '';
    } catch (_) {}
    if (stored.isEmpty) return {};

    // Try AES decryption (new format).
    try {
      await EncryptionService.instance.init();
      if (EncryptionService.instance.isAvailable) {
        return jsonDecode(EncryptionService.instance.decrypt(stored));
      }
    } catch (_) {}

    // Fallback to Base64 — when encryption was unavailable at write time.
    // On success, re-save with AES so the next read is encrypted.
    try {
      final jsonString = utf8.decode(base64Decode(stored));
      final data = jsonDecode(jsonString);
      try {
        await EncryptionService.instance.init();
        if (EncryptionService.instance.isAvailable) {
          await WriteCache.setString(
              key: key, value: EncryptionService.instance.encrypt(jsonString));
        }
      } catch (_) {}
      return data;
    } catch (_) {
      return {};
    }
  }

  void clear() {
    appUserDetail = {};
    userInfo = {};
  }
}
