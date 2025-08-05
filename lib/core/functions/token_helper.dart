import 'package:flutter_template/core/helpers/shared_preferences_helper.dart';

class TokenHelper {
  static const String SHARED_PREFERENCE_KEY_CLIENT_TOKEN = 'client_token';
  static const String SHARED_PREFERENCE_KEY_ACCESS_TOKEN = 'accessToken';

  static final TokenHelper shared = TokenHelper();

  String? _clientToken;

  String? getClientToken() => _clientToken;

  void setClientToken(String token) => this._clientToken = token;

  void clearClientToken() => this._clientToken = null;

  Future<String?> getAccessToken() async {
    final String? _accessToken = await SharedPreferencesHelper.shared
        .getStringDataFromSharedPreferences(SHARED_PREFERENCE_KEY_ACCESS_TOKEN);

    return _accessToken;
  }

  void setAccessToken(String token) =>
      SharedPreferencesHelper.shared.setStringDataToSharedPreferences(
          SHARED_PREFERENCE_KEY_ACCESS_TOKEN, token);

  void clearAccessToken() => SharedPreferencesHelper.shared
      .removeDataFromSharedPreferences(SHARED_PREFERENCE_KEY_ACCESS_TOKEN);
}
