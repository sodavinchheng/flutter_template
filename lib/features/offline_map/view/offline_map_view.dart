import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_template/core/functions/enum_helper.dart';
import 'package:flutter_template/core/helpers/location_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';
import 'package:flutter_template/core/views/error/default_error_view.dart';
import 'package:flutter_template/core/views/error/something_went_wrong_view.dart';
import 'package:flutter_template/features/offline_map/data/map_helper.dart';
import 'package:flutter_template/features/offline_map/view/area_type_indicator.dart';

class OfflineMapView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: MapHelper.shared.setUpMap(context),
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.done:
            if (snapshot.hasError)
              return SomethingWentWrongView();
            else if (snapshot.hasData) {
              final Map<String, dynamic> _mapData = snapshot.data!;
              final bool _isGoogleApiAvailable =
                  _mapData[MapHelper.MAP_DATA_IS_GOOGLE_API_AVAILABLE] ?? true;

              if (_isGoogleApiAvailable)
                return _GoogleMapView(_mapData);
              else
                return DefaultErrorView(
                    message:
                        'Google Services Is Not Available On This Device, Or It Is Disabled. Please Enable Google Play Servies In Order To View The Offline Map');
            } else
              return DefaultErrorView(message: 'Cannot Build Map');
          default:
            return Container(child: Center(child: CircularProgressIndicator()));
        }
      },
    );
  }
}

class _GoogleMapView extends StatefulWidget {
  final Map<String, dynamic> mapData;

  _GoogleMapView(this.mapData);

  @override
  __GoogleMapViewState createState() => __GoogleMapViewState();
}

class __GoogleMapViewState extends State<_GoogleMapView>
    with WidgetsBindingObserver {
  final LatLng _initialPosition = LatLng(35.6813, 139.7671);

  final LatLng _southwestBounds = LatLng(35.6702, 139.7312);

  final LatLng _northeastBounds = LatLng(35.7124, 139.7832);

  late LatLngBounds _bounds;
  late Set<Marker> _allMapMarkers;
  late Set<Marker> _mapMarkers;
  late bool _isLocationEnabled;
  late LatLng _currentLocation;
  late bool _isInNetwork;

  Set<AreaTypes> _filters = {};

  void _filterAreaTypes(AreaTypes type, bool filterOn) {
    if (filterOn)
      _filters.add(type);
    else
      _filters.remove(type);

    if (_filters.isEmpty)
      setState(() => _mapMarkers = _allMapMarkers);
    else
      setState(() {
        _mapMarkers = _allMapMarkers.where((marker) {
          bool _isIncluded = false;
          for (final filter in _filters) {
            if (marker.markerId.toString().split('(')[1].split('_')[0] ==
                getEnumRawValue(filter)) {
              _isIncluded = true;
              break;
            }
          }

          return _isIncluded;
        }).toSet();
      });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      final bool _permissionEnabled =
          await LocationHelper.shared.requestLocationServicePermission();

      setState(() => _isLocationEnabled = _permissionEnabled);

      if (_permissionEnabled) {
        final LatLng _location =
            await LocationHelper.shared.getCurrentLocation();
        setState(() => _isInNetwork = _bounds.contains(_location));
      } else
        setState(() => _isInNetwork = true);
    }
  }

  void _onServiceStatusChanged(ServiceStatus status) async {
    if (Theme.of(context).platform != TargetPlatform.iOS &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      final bool _enabled = status == ServiceStatus.enabled;

      setState(() => _isLocationEnabled = _enabled);

      if (_enabled) {
        final bool _permissionEnabled =
            await LocationHelper.shared.requestLocationServicePermission();

        setState(() => _isLocationEnabled = _permissionEnabled);

        if (_permissionEnabled) {
          final LatLng _location =
              await LocationHelper.shared.getCurrentLocation();
          setState(() => _isInNetwork = _bounds.contains(_location));
        } else
          setState(() => _isInNetwork = true);
      } else
        setState(() => _isInNetwork = true);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    LocationHelper.shared.listenToServiceStatusChange(_onServiceStatusChanged);

    _bounds = LatLngBounds(
      southwest: _southwestBounds,
      northeast: _northeastBounds,
    );

    _allMapMarkers = widget.mapData[MapHelper.MAP_DATA_MAP_MARKERS] ?? {};
    _mapMarkers = widget.mapData[MapHelper.MAP_DATA_MAP_MARKERS] ?? {};
    _isLocationEnabled =
        widget.mapData[MapHelper.MAP_DATA_IS_LOCATION_ENABLED] ?? false;
    _currentLocation =
        widget.mapData[MapHelper.MAP_DATA_CURRENT_LOCATION] ?? _initialPosition;
    _isInNetwork = _bounds.contains(_currentLocation);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    LocationHelper.shared.stopListeningToServiceStatusChange();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _initialPosition,
            zoom: 17.5,
          ),
          mapType: MapType.normal,
          cameraTargetBounds: CameraTargetBounds(_bounds),
          minMaxZoomPreference: MinMaxZoomPreference(15.0, 18.0),
          markers: _mapMarkers,
          mapToolbarEnabled: false,
          myLocationEnabled: _isLocationEnabled && _isInNetwork,
          myLocationButtonEnabled: _isLocationEnabled && _isInNetwork,
        ),
        Column(
          children: [
            _isLocationEnabled ? SizedBox() : _LocationDisabledIndicator(),
            _isInNetwork ? SizedBox() : _NotInNetworkIndicator(),
          ],
        ),
        AreaTypeIndicators(_filterAreaTypes),
      ],
    );
  }
}

class _LocationDisabledIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('location_disabled_indicator'),
      direction: DismissDirection.vertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(top: 10),
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey,
                  blurRadius: 2,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: createInkWell(
              onTap: () => showAlertDialog(
                context: context,
                title: 'Location Disabled',
                message:
                    'Go To Settings To Turn On & Allow Access To Your Location In Order To Show Your Current Location On The Map',
                dismissText: 'Okay',
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_off,
                    color: Theme.of(context).primaryColor,
                  ),
                  Text(
                    'Location Disabled',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotInNetworkIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('not_in_network_indicator'),
      direction: DismissDirection.vertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(top: 10),
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey,
                  blurRadius: 2,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            child: createInkWell(
              onTap: () => showAlertDialog(
                context: context,
                title: 'Not In Network',
                message:
                    'It Looks Like You Are Not In Network. You Can Still View Our Locations And Services.',
                dismissText: 'Okay',
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_off,
                    color: Theme.of(context).primaryColor,
                  ),
                  Text(
                    'Not In Network',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
