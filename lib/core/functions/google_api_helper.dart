import 'package:flutter/material.dart' show BuildContext, Theme, TargetPlatform;
import 'package:google_api_availability/google_api_availability.dart';

Future<bool> isGoogleApiAvailable(BuildContext context) async {
  if (Theme.of(context).platform == TargetPlatform.iOS) return true;

  final GooglePlayServicesAvailability _available =
      await GoogleApiAvailability.instance.checkGooglePlayServicesAvailability();

  return _available == GooglePlayServicesAvailability.success ||
      _available == GooglePlayServicesAvailability.serviceVersionUpdateRequired ||
      _available == GooglePlayServicesAvailability.serviceUpdating ||
      _available == GooglePlayServicesAvailability.serviceDisabled;
}
