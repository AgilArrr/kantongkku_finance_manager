import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyUser = 'auth_user';
  static const _keySession = 'auth_session';

  Future<bool> login({required String email, required String password}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('registered_email');
    final savedPassword = prefs.getString('registered_password');

    if (savedEmail == email && savedPassword == password) {
      await prefs.setBool(_keySession, true);
      return true;
    }
    return false;
  }

  Future<bool> register({required String email, required String password}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('registered_email', email);
    await prefs.setString('registered_password', password);
    await prefs.setBool(_keySession, true);
    return true;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySession) ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySession, false);
  }
}
