import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static const String _tokenKey = "auth_token";
  static const String _userIdKey = "user_id";

  // Delete token (logout)
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }



static Future<void> saveToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_tokenKey, token);
}

static Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_tokenKey);
}

static Future<void> saveUserId(String id) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_userIdKey, id);
}

static Future<String?> getUserId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_userIdKey);
}

static Future<void> clearAll() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_tokenKey);
  await prefs.remove(_userIdKey);
}

}

