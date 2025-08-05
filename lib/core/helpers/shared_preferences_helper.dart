import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHelper {
  static final SharedPreferencesHelper shared = SharedPreferencesHelper();

  Future<SharedPreferences> _getSharedPreferencesInstance() async {
    return SharedPreferences.getInstance();
  }

  Future<String?> getStringDataFromSharedPreferences(String key) async {
    final SharedPreferences _preference = await _getSharedPreferencesInstance();

    return _preference.getString(key);
  }

  Future<int?> getIntDataFromSharedPreferences(String key) async {
    final SharedPreferences _preference = await _getSharedPreferencesInstance();

    return _preference.getInt(key);
  }

  void setStringDataToSharedPreferences(String key, String value) async {
    final SharedPreferences _preference = await _getSharedPreferencesInstance();
    await _preference.setString(key, value);
  }

  void setIntDataToSharedPreferences(String key, int value) async {
    final SharedPreferences _preference = await _getSharedPreferencesInstance();
    await _preference.setInt(key, value);
  }

  void removeDataFromSharedPreferences(String key) async {
    final SharedPreferences _preference = await _getSharedPreferencesInstance();
    await _preference.remove(key);
  }
}
