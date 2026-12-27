import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key-value storage for sensitive session data.
///
/// Uses platform keychain (iOS) / EncryptedSharedPreferences (Android).
/// Non-sensitive prefs (style preference, onboarding flag) stay in
/// SharedPreferences — only tokens and session hints go here.
class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Keys
  static const _keyLastAnalysisId = 'last_analysis_id';
  static const _keySessionUserId = 'session_user_id';
  static const _keyAccessToken = 'access_token';

  Future<void> saveLastAnalysisId(String id) =>
      _storage.write(key: _keyLastAnalysisId, value: id);

  Future<String?> getLastAnalysisId() =>
      _storage.read(key: _keyLastAnalysisId);

  Future<void> saveSessionUserId(String uid) =>
      _storage.write(key: _keySessionUserId, value: uid);

  Future<String?> getSessionUserId() =>
      _storage.read(key: _keySessionUserId);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _keyAccessToken, value: token);

  Future<String?> getAccessToken() =>
      _storage.read(key: _keyAccessToken);

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _keySessionUserId);
    await _storage.delete(key: _keyAccessToken);
  }
}
