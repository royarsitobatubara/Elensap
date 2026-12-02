import 'package:app/core/app_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static late SharedPreferences _prefs;

  static const String _isFirstLaunch = 'is_first_launch';
  static const String _username      = 'username';
  static const String _password      = 'password';
  static const String _avatar        = 'avatar';

  static Future<void> init() async => _prefs = await SharedPreferences.getInstance();

  static bool get isFirstLaunch => _prefs.getBool(_isFirstLaunch) ?? true;
  static Future<bool> setFirstLaunch (bool value) => _prefs.setBool(_isFirstLaunch, value);

  static String get username => _prefs.getString(_username) ?? 'User';
  static Future<bool> setUsername (String value) => _prefs.setString(_username, value);

  static String get password => _prefs.getString(_password) ?? '-';
  static Future<bool> setPassword (String value) => _prefs.setString(_password, value);

  static String get avatar => _prefs.getString(_avatar) ?? AppImage.photoDefault;
  static Future<bool> setAvatar (String value) => _prefs.setString(_avatar, value);

  static Future<bool> clearAll() => _prefs.clear();
  static const String _userId = 'user_id';

  static String get userId => _prefs.getString(_userId) ?? '';
  static Future<bool> setUserId(String value) => _prefs.setString(_userId, value);
}