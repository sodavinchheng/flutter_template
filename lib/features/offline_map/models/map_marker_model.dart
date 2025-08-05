class MapMarkerModel {
  static const String MAP_MARKER_ICON = 'icon';
  static const String MAP_MARKER_ID = 'id';
  static const String MAP_MARKER_IMAGES = 'images';
  static const String MAP_MARKER_LAT_LNG = 'latLng';
  static const String MAP_MARKER_LATITUDE = 'latitude';
  static const String MAP_MARKER_LONGITUDE = 'longitude';
  static const String MAP_MARKER_SNIPPET = 'snippet';
  static const String MAP_MARKER_TITLE = 'title';

  final String icon;
  final String id;
  final List images;
  final Map latLng;
  final String snippet;
  final String title;

  MapMarkerModel.fromJson(Map<String, dynamic> data)
      : this.icon = data[MAP_MARKER_ICON] ?? '',
        this.id = data[MAP_MARKER_ID] ?? '',
        this.images = data[MAP_MARKER_IMAGES] ?? [],
        this.latLng = data[MAP_MARKER_LAT_LNG] ?? Map(),
        this.snippet = data[MAP_MARKER_SNIPPET] ?? '',
        this.title = data[MAP_MARKER_TITLE] ?? '';
}
