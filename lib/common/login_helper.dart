import 'package:shared_preferences/shared_preferences.dart';

class LoginHelper {
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_token');
    return userId != null;
  }

  static Future<void> clearLoginData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('user_last_name');
    await prefs.remove('user_first_name');
    await prefs.remove('user_email');
    await prefs.remove('user_phone_number');
    await prefs.remove('user_access_token');
    await prefs.remove('login_expiry_time');
  }
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId'); // Retrieve the user 
  }
}

