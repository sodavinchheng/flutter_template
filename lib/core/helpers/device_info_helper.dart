import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:device_info/device_info.dart';
import 'package:flutter/material.dart' show BuildContext, Theme, TargetPlatform;
import 'package:flutter_template/core/firebase/firebase_cloud_messaging_helper.dart';
import 'package:flutter_template/core/firebase/firestore_helper.dart';
import 'package:flutter_template/core/functions/google_api_helper.dart';

class DeviceInfoHelper {
  static const String DEVICE_IS_ACTIVE = 'isActive';
  static const String DEVICE_ID = 'deviceID';
  static const String DEVICE_OS = 'deviceOS';
  static const String DEVICE_IS_GOOGLE_API_AVAILABLE = 'isGoogleApiAvailable';
  static const String DEVICE_FCM_TOKEN = 'fcmToken';
  static const String DEVICE_UPDATED_AT = 'updatedAt';

  static final DeviceInfoHelper shared = DeviceInfoHelper();

  Future<String> getDeviceID(BuildContext context) async {
    final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();

    if (Theme.of(context).platform == TargetPlatform.iOS) {
      final IosDeviceInfo _deviceInfo = await _deviceInfoPlugin.iosInfo;

      return _deviceInfo.identifierForVendor;
    } else {
      final AndroidDeviceInfo _deviceInfo = await _deviceInfoPlugin.androidInfo;

      return _deviceInfo.androidId;
    }
  }

  Future<void> saveDeviceInfoToFirestore(BuildContext context) async {
    await Future.delayed(Duration(microseconds: 1));

    final String _deviceID = await getDeviceID(context);
    final String _deviceOS =
        Theme.of(context).platform == TargetPlatform.iOS ? 'iOS' : 'Android';
    final bool _isGoogleApiAvailable = await isGoogleApiAvailable(context);
    final String _fcmToken =
        await FirebaseCloudMessagingHelper.shared.getFCMToken(context) ?? '';

    FirestoreHelper.shared.setDocumentFields(
      path: FirestoreCollectionPaths.devices,
      docName: _deviceID,
      fields: {
        DEVICE_IS_ACTIVE: true,
        DEVICE_ID: _deviceID,
        DEVICE_OS: _deviceOS,
        DEVICE_IS_GOOGLE_API_AVAILABLE: _isGoogleApiAvailable,
        DEVICE_FCM_TOKEN: _fcmToken,
        DEVICE_UPDATED_AT: Timestamp.now(),
      },
      merge: true,
    );
  }

  Future<void> removeDeviceInfoFromFirestore(BuildContext context) async {
    await Future.delayed(Duration(microseconds: 1));

    final String _deviceID = await getDeviceID(context);

    await FirestoreHelper.shared.removeDocumentFromFirestore(
      path: FirestoreCollectionPaths.devices,
      docName: _deviceID,
    );
  }
}
