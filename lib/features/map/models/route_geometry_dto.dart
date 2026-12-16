import 'package:latlong2/latlong.dart';

class RouteGeometryDto {
  const RouteGeometryDto({
    required this.routeId,
    this.routeShortName,
    this.routeLongName,
    required this.variants,
  });

  final String routeId;
  final String? routeShortName;
  final String? routeLongName;
  final List<RouteVariantGeometryDto> variants;

  factory RouteGeometryDto.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'] as List<dynamic>? ?? const [];
    return RouteGeometryDto(
      routeId: json['routeId'] as String? ?? '',
      routeShortName: json['routeShortName'] as String?,
      routeLongName: json['routeLongName'] as String?,
      variants: [
        for (final item in rawVariants)
          if (item is Map<String, dynamic>)
            RouteVariantGeometryDto.fromJson(item),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'routeId': routeId,
    'routeShortName': routeShortName,
    'routeLongName': routeLongName,
    'variants': variants.map((v) => v.toJson()).toList(),
  };
}

class RouteVariantGeometryDto {
  const RouteVariantGeometryDto({
    this.directionId,
    this.representativeTripId,
    this.shapeId,
    required this.stops,
    required this.polyline,
  });

  final String? directionId;
  final String? representativeTripId;
  final String? shapeId;
  final List<StopDto> stops;
  final List<GeoPointDto> polyline;

  List<LatLng> get latLngPoints =>
      polyline.map((p) => LatLng(p.lat, p.lon)).toList(growable: false);

  factory RouteVariantGeometryDto.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'] as List<dynamic>? ?? const [];
    final rawPolyline = json['polyline'] as List<dynamic>? ?? const [];
    return RouteVariantGeometryDto(
      directionId: json['directionId']?.toString(),
      representativeTripId: json['representativeTripId'] as String?,
      shapeId: json['shapeId'] as String?,
      stops: [
        for (final item in rawStops)
          if (item is Map<String, dynamic>) StopDto.fromJson(item),
      ],
      polyline: [
        for (final item in rawPolyline)
          if (item is Map<String, dynamic>) GeoPointDto.fromJson(item),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'directionId': directionId,
    'representativeTripId': representativeTripId,
    'shapeId': shapeId,
    'stops': stops.map((s) => s.toJson()).toList(),
    'polyline': polyline.map((p) => p.toJson()).toList(),
  };
}

class StopDto {
  const StopDto({
    required this.stopId,
    required this.stopName,
    this.lat,
    this.lon,
  });

  final String stopId;
  final String stopName;
  final double? lat;
  final double? lon;

  bool get hasValidCoordinates => lat != null && lon != null;

  factory StopDto.fromJson(Map<String, dynamic> json) {
    return StopDto(
      stopId: json['stopId'] as String? ?? '',
      stopName: json['stopName'] as String? ?? '',
      lat: _toDouble(json['lat']),
      lon: _toDouble(json['lon']),
    );
  }

  Map<String, dynamic> toJson() => {
    'stopId': stopId,
    'stopName': stopName,
    'lat': lat,
    'lon': lon,
  };
}

class GeoPointDto {
  const GeoPointDto({required this.lat, required this.lon});

  final double lat;
  final double lon;

  factory GeoPointDto.fromJson(Map<String, dynamic> json) {
    return GeoPointDto(
      lat: _toDouble(json['lat']) ?? 0.0,
      lon: _toDouble(json['lon']) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lon': lon};
}

double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
