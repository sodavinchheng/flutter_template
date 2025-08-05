import 'package:request_permission/request_permission.dart';

enum AndroidPermissions {
  camera,
  location,
  microphone,
  phone,
}

class AndroidPermissionsHelper {
  static final AndroidPermissionsHelper shared = AndroidPermissionsHelper();

  RequestPermission _requestPermission = RequestPermission.instace;

  String _getAndroidPermissionString(AndroidPermissions permission) {
    String permissionName = '';
    switch (permission) {
      case AndroidPermissions.camera:
        permissionName = 'CAMERA';
        break;
      case AndroidPermissions.location:
        permissionName = 'ACCESS_FINE_LOCATION';
        break;
      case AndroidPermissions.microphone:
        permissionName = 'RECORD_AUDIO';
        break;
      case AndroidPermissions.phone:
        permissionName = 'CALL_PHONE';
        break;
    }

    return 'android.permission.$permissionName';
  }

  Future<void> requestPermission(AndroidPermissions permission) async {
    final String _permission = _getAndroidPermissionString(permission);
    final bool _hasPermission = await _requestPermission.hasAndroidPermission(_permission);

    if (!_hasPermission) _requestPermission.requestAndroidPermission(_permission);
  }
}
