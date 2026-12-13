import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

abstract final class AppLocation {
  static const String lvivRegion = 'lviv';
  static const LatLng lvivCenter = LatLng(
    49.840774367704036,
    24.02783026209172,
  );
  static final LatLngBounds lvivBounds = LatLngBounds(
    const LatLng(49.7654153067592, 23.900869623497982),
    const LatLng(49.899993723835365, 24.128155441196775),
  );
}
