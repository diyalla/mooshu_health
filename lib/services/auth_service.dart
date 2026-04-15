import 'package:shared_preferences/shared_preferences.dart';

/// Manages staff authentication using SharedPreferences.
/// Credentials are hardcoded — in a real app these would come from the server.
class AuthService {
  static const String _loggedInKey = 'isLoggedIn';

  // Demo credentials
  static const String validUsername = 'admin';
  static const String validPassword = 'mooshu2026';

  /// Returns true if a session is already saved on this device.
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }

  /// Validates credentials and saves a session. Returns true on success.
  static Future<bool> login(String username, String password) async {
    if (username.trim() == validUsername &&
        password.trim() == validPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_loggedInKey, true);
      return true;
    }
    return false;
  }

  /// Clears the saved session.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }
}
