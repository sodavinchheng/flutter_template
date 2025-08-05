import 'package:flutter/material.dart'
    show
        BuildContext,
        Theme,
        TargetPlatform,
        ImageConfiguration,
        showModalBottomSheet;
import 'package:google_maps_flutter/google_maps_flutter.dart'
    show LatLng, BitmapDescriptor, Marker, MarkerId;
import 'package:flutter_template/core/functions/google_api_helper.dart';
import 'package:flutter_template/core/functions/json_helper.dart';
import 'package:flutter_template/core/helpers/location_helper.dart';
import 'package:flutter_template/features/offline_map/models/map_marker_model.dart';
import 'package:flutter_template/features/offline_map/view/map_marker_detail.dart';

class MapHelper {
  static const String ASSET_FILE_PATH_MAP_MARKERS = 'assets/map/markers.json';
  static const String ASSET_FILE_PATH_MAP_MARKERS_IMAGE =
      'assets/map/marker.png';
  static const String ASSET_FILE_PATH_MAP_MARKERS_IMAGE_3X =
      'assets/map/3.0x/marker.png';

  static const String MAP_DATA_IS_GOOGLE_API_AVAILABLE = 'isGoogleApiAvailable';
  static const String MAP_DATA_MAP_MARKERS = 'mapMarkers';
  static const String MAP_DATA_IS_LOCATION_ENABLED = 'isLocationEnabled';
  static const String MAP_DATA_CURRENT_LOCATION = 'currentLocation';

  static final MapHelper shared = MapHelper();

  Future<List<MapMarkerModel>> _getMapMarkerModels() async {
    List _mapMarkers = await readJsonFromAssets(ASSET_FILE_PATH_MAP_MARKERS);

    _mapMarkers =
        _mapMarkers.map((marker) => MapMarkerModel.fromJson(marker)).toList();

    return _mapMarkers as List<MapMarkerModel>;
  }

  Future<BitmapDescriptor> _getMapMarkerIcon(BuildContext context) async {
    BitmapDescriptor? _mapIcon;

    Theme.of(context).platform == TargetPlatform.iOS
        ? _mapIcon = await BitmapDescriptor.fromAssetImage(
            ImageConfiguration(),
            ASSET_FILE_PATH_MAP_MARKERS_IMAGE,
          )
        : _mapIcon = await BitmapDescriptor.fromAssetImage(
            ImageConfiguration(),
            ASSET_FILE_PATH_MAP_MARKERS_IMAGE_3X,
          );

    return _mapIcon;
  }

  void _onMapMarkerTapped(
    BuildContext context,
    String title,
    String snippet,
    List images,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (builder) => MapMarkerDetail(
        title: title,
        snippet: snippet,
        images: images,
      ),
    );
  }

  Future<Set<Marker>> _getMapMarkers(BuildContext context) async {
    final List<MapMarkerModel> _mapMarkerModels = await _getMapMarkerModels();
    final BitmapDescriptor _mapIcon = await _getMapMarkerIcon(context);

    final Set<Marker> _mapMarkers = _mapMarkerModels.map((marker) {
      final LatLng _position = LatLng(
        marker.latLng[MapMarkerModel.MAP_MARKER_LATITUDE] ?? 0.0,
        marker.latLng[MapMarkerModel.MAP_MARKER_LONGITUDE] ?? 0.0,
      );

      return Marker(
        markerId: MarkerId(marker.id),
        icon: _mapIcon,
        position: _position,
        onTap: () => _onMapMarkerTapped(
          context,
          marker.title,
          marker.snippet,
          marker.images,
        ),
        consumeTapEvents: true,
      );
    }).toSet();

    return _mapMarkers;
  }

  Future<Map<String, dynamic>> setUpMap(BuildContext context) async {
    final bool _isGoogleApiAvailable = await isGoogleApiAvailable(context);

    if (_isGoogleApiAvailable) {
      final Set<Marker> _mapMarkers = await _getMapMarkers(context);
      final bool _isLocationEnabled =
          await LocationHelper.shared.requestLocationServicePermission();

      if (_isLocationEnabled) {
        final LatLng _currentLocation =
            await LocationHelper.shared.getCurrentLocation();

        return {
          MAP_DATA_IS_GOOGLE_API_AVAILABLE: _isGoogleApiAvailable,
          MAP_DATA_MAP_MARKERS: _mapMarkers,
          MAP_DATA_IS_LOCATION_ENABLED: _isLocationEnabled,
          MAP_DATA_CURRENT_LOCATION: _currentLocation,
        };
      }

      return {
        MAP_DATA_IS_GOOGLE_API_AVAILABLE: _isGoogleApiAvailable,
        MAP_DATA_MAP_MARKERS: _mapMarkers,
        MAP_DATA_IS_LOCATION_ENABLED: _isLocationEnabled,
      };
    }
    return {MAP_DATA_IS_GOOGLE_API_AVAILABLE: _isGoogleApiAvailable};
  }
}
