import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _tokenKey = 'token';
  static const _emailKey = 'user_email';
  static const _userNameKey = 'user_name';

  SecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> saveUser({String? email, String? userName}) async {
    if (email != null) await _storage.write(key: _emailKey, value: email);
    if (userName != null) {
      await _storage.write(key: _userNameKey, value: userName);
    }
  }

  Future<String?> getEmail() => _storage.read(key: _emailKey);

  Future<String?> getUserName() => _storage.read(key: _userNameKey);

  // Call this on logout — clears everything so the next launch
  // goes back to the Login screen.
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}