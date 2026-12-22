// Class to store the sensitive info in keychain
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageServices {
  final storage = const FlutterSecureStorage();

  Future writeValue(String key, String value) async {
    await storage.write(
        key: key,
        value: value,
        iOptions: const IOSOptions(
            accessibility: KeychainAccessibility.first_unlock));
  }

  Future<String?> readValue(String key) async {
    String? value = await storage.read(key: key);
    return value;
  }

  Future deleteValue(String key) async {
    await storage.delete(key: key);
  }

  Future deleteAllValues() async {
    await storage.deleteAll();
  }
}
