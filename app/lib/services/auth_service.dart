import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyToken = 'auth_token';
  static const _keyPhone = 'user_phone';
  static const _keyName = 'user_name';
  static const _keyId = 'user_id';

  Future<void> saveLogin(String token, int id, String phone, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setInt(_keyId, id);
    await prefs.setString(_keyPhone, phone);
    await prefs.setString(_keyName, name);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, String?>> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getInt(_keyId)?.toString(),
      'phone': prefs.getString(_keyPhone),
      'name': prefs.getString(_keyName),
    };
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
  }
}
