import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter_template/core/helpers/device_info_helper.dart';
import 'package:flutter_template/core/functions/google_api_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';

class FirebaseCloudMessagingHelper {
  static final FirebaseCloudMessagingHelper shared = FirebaseCloudMessagingHelper();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> requestPushNotificationsPermission() async {
    await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }

  Future<bool> isNotificationsEnabled() async {
    final NotificationSettings _settings = await _fcm.getNotificationSettings();

    return _settings.authorizationStatus == AuthorizationStatus.authorized ||
        _settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<void> setUpFirebaseCloudMessaging(BuildContext context) async {
    void _alertNotification(RemoteMessage message) {
      if (message.notification == null) return;
      if (message.notification!.title!.toLowerCase().contains('has been change')) return;
      showAlertDialog(
        context: context,
        title: message.notification?.title ?? 'No Title',
        message: message.notification?.body ?? 'No Body',
      );
    }

    _fcm.getInitialMessage().then((message) {
      if (message != null) _alertNotification(message);
    });

    _fcm.onTokenRefresh.listen((token) {
      print('Token Refresh: $token');
      DeviceInfoHelper.shared.saveDeviceInfoToFirestore(context);
    });

    // _fcm.setForegroundNotificationPresentationOptions(
    //   alert: true,
    //   badge: true,
    //   sound: true,
    // );

    FirebaseMessaging.onMessageOpenedApp.listen(_alertNotification);

    FirebaseMessaging.onMessage.listen(_alertNotification);
  }

  Future<String?> getFCMToken(BuildContext context) async {
    final bool _isGoogleApiAvailable = await isGoogleApiAvailable(context);

    if (!_isGoogleApiAvailable) return '';

    final String? _token = await _fcm.getToken();

    print('FCMToken: $_token');

    return _token;
  }
}
