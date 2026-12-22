import 'package:dryclean_pe_customer/app/core/services/encryption_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await EncryptionService.instance.init();
    await _openBoxSafely('userBox');
  }

  static Box get userBox => Hive.box('userBox');

  static Future<Box> getBox(String name) async {
    if (!Hive.isBoxOpen(name)) {
      return await _openBoxSafely(name);
    }
    return Hive.box(name);
  }

  // Opens box with AES cipher if encryption is available.
  // If the existing box is unencrypted (old format after update), deletes it
  // and reopens encrypted — cached API data will be re-fetched from the server.
  // Falls back to unencrypted if secure storage is unavailable.
  static Future<Box> _openBoxSafely(String name) async {
    final keyBytes = await EncryptionService.instance.getHiveEncryptionKey();

    if (keyBytes == null) {
      // Secure storage unavailable — open without encryption
      return await Hive.openBox(name);
    }

    final cipher = HiveAesCipher(keyBytes);
    try {
      return await Hive.openBox(name, encryptionCipher: cipher);
    } catch (_) {
      // Box exists in unencrypted format — close it if needed, then delete
      try {
        if (Hive.isBoxOpen(name)) await Hive.box(name).close();
      } catch (_) {}
      try {
        await Hive.deleteBoxFromDisk(name);
      } catch (_) {}
      return await Hive.openBox(name, encryptionCipher: cipher);
    }
  }
}
