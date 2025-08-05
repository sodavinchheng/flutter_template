import 'package:flutter_config/flutter_config.dart';

class AppConstants {
  static String get appName => FlutterConfig.get('APP_NAME');
  static String get termsAndConditionsURL =>
      FlutterConfig.get('TERMS_AND_CONDITIONS_URL');
  static String get privacyPolicyURL => FlutterConfig.get('PRIVACY_POLICY_URL');
  static String get userManualURL => FlutterConfig.get('USER_MANUAL_URL');
}
