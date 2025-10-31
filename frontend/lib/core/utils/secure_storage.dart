import 'package:shared_preferences/shared_preferences.dart';
import 'package:streamsync_lite/core/constants/app_constants.dart';

class SecureStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Token management
  static Future<void> saveAccessToken(String token) async {
    await _prefs?.setString(AppConstants.accessTokenKey, token);
  }

  static Future<String?> getAccessToken() async {
    return _prefs?.getString(AppConstants.accessTokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _prefs?.setString(AppConstants.refreshTokenKey, token);
  }

  static Future<String?> getRefreshToken() async {
    return _prefs?.getString(AppConstants.refreshTokenKey);
  }

  static Future<void> clearTokens() async {
    await _prefs?.remove(AppConstants.accessTokenKey);
    await _prefs?.remove(AppConstants.refreshTokenKey);
  }

  // User data
  static Future<void> saveUserId(String userId) async {
    await _prefs?.setString(AppConstants.userIdKey, userId);
  }

  static Future<String?> getUserId() async {
    return _prefs?.getString(AppConstants.userIdKey);
  }

  // FCM Token
  static Future<void> saveFcmToken(String token) async {
    await _prefs?.setString(AppConstants.fcmTokenKey, token);
  }

  static Future<String?> getFcmToken() async {
    return _prefs?.getString(AppConstants.fcmTokenKey);
  }

  // Theme
  static Future<void> saveThemeMode(String themeMode) async {
    await _prefs?.setString(AppConstants.themeKey, themeMode);
  }

  static Future<String?> getThemeMode() async {
    return _prefs?.getString(AppConstants.themeKey);
  }

  // Generic storage methods
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  static bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  static Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  static int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  static Future<void> clear() async {
    await _prefs?.clear();
  }

  static bool containsKey(String key) {
    return _prefs?.containsKey(key) ?? false;
  }
}