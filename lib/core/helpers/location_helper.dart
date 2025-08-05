import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:location/location.dart';

class LocationHelper {
  static final LocationHelper shared = LocationHelper();

  Location _location = Location();

  StreamSubscription<ServiceStatus>? _serviceStatusStream;

  void listenToServiceStatusChange(void Function(ServiceStatus) onServiceStatusChange) =>
      _serviceStatusStream = Geolocator.getServiceStatusStream().listen(onServiceStatusChange);

  void stopListeningToServiceStatusChange() => _serviceStatusStream?.cancel();

  Future<bool> isLocationServiceEnabled() async {
    print('Service Requested');
    final bool _locationServiceEnabled = await _location.serviceEnabled();
    print('After Requesting Service $_locationServiceEnabled');

    return _locationServiceEnabled;
  }

  Future<bool> requestLcoationService() async {
    final bool _locationServiceEnabled = await _location.requestService();

    return _locationServiceEnabled;
  }

  Future<bool> requestLocationServicePermission() async {
    if (await isLocationServiceEnabled()) {
      print('Permission Requested');
      final LocationPermission _permissionStatus = await Geolocator.requestPermission();
      print('After Requesting Permission $_permissionStatus');

      if (_permissionStatus == LocationPermission.denied || _permissionStatus == LocationPermission.deniedForever)
        return false;
      return true;
    }
    return false;
  }

  Future<LatLng> getCurrentLocation() async {
    final LocationData _locationData = await _location.getLocation();
    final LatLng _currentLocation = LatLng(_locationData.latitude ?? 0.0, _locationData.longitude ?? 0.0);

    return _currentLocation;
  }
}
