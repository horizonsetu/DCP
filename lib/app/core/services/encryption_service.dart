import 'dart:convert';
import 'dart:math';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static EncryptionService? _instance;
  static EncryptionService get instance => _instance ??= EncryptionService._();
  EncryptionService._();

  // Same options as the existing SecureStorageServices — avoids compatibility
  // issues with encryptedSharedPreferences on certain Android configurations.
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  enc.Encrypter? _encrypter;
  enc.IV? _iv;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      String? keyStr = await _storage.read(key: 'app_enc_key');
      String? ivStr = await _storage.read(key: 'app_enc_iv');

      if (keyStr == null) {
        final keyBytes =
            List<int>.generate(32, (_) => Random.secure().nextInt(256));
        keyStr = base64Encode(keyBytes);
        await _storage.write(key: 'app_enc_key', value: keyStr);
      }

      if (ivStr == null) {
        final ivBytes =
            List<int>.generate(16, (_) => Random.secure().nextInt(256));
        ivStr = base64Encode(ivBytes);
        await _storage.write(key: 'app_enc_iv', value: ivStr);
      }

      final key = enc.Key(base64Decode(keyStr));
      _iv = enc.IV(base64Decode(ivStr));
      _encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      _initialized = true;
    } catch (_) {
      // If secure storage is unavailable (e.g. Keystore not ready), mark as
      // not initialized so callers know encryption is unavailable.
      _initialized = false;
    }
  }

  bool get isAvailable => _initialized;

  String encrypt(String plainText) {
    if (!_initialized) throw StateError('EncryptionService not initialized');
    return _encrypter!.encrypt(plainText, iv: _iv!).base64;
  }

  String decrypt(String encryptedBase64) {
    if (!_initialized) throw StateError('EncryptionService not initialized');
    return _encrypter!.decrypt64(encryptedBase64, iv: _iv!);
  }

  /// 32-byte key for Hive AES cipher, separate from the prefs key.
  Future<List<int>?> getHiveEncryptionKey() async {
    await init();
    if (!_initialized) return null;
    try {
      String? keyStr = await _storage.read(key: 'hive_enc_key');
      if (keyStr == null) {
        final keyBytes =
            List<int>.generate(32, (_) => Random.secure().nextInt(256));
        keyStr = base64Encode(keyBytes);
        await _storage.write(key: 'hive_enc_key', value: keyStr);
      }
      return base64Decode(keyStr);
    } catch (_) {
      return null;
    }
  }
}
