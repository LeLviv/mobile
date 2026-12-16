class VehicleFeed {
  const VehicleFeed({
    this.feedTimestamp,
    this.gtfsRealtimeVersion,
    required this.vehicles,
  });

  final DateTime? feedTimestamp;
  final String? gtfsRealtimeVersion;
  final List<VehiclePosition> vehicles;

  factory VehicleFeed.fromJson(Map<String, dynamic> json) {
    final rawVehicles = json['vehicles'] as List<dynamic>? ?? const [];
    return VehicleFeed(
      feedTimestamp: _parseDateTime(json['feedTimestamp']),
      gtfsRealtimeVersion: json['gtfsRealtimeVersion'] as String?,
      vehicles: [
        for (final item in rawVehicles)
          if (item is Map<String, dynamic>) VehiclePosition.fromJson(item),
      ],
    );
  }
}

class VehiclePosition {
  const VehiclePosition({
    this.entityId,
    this.vehicle,
    this.trip,
    this.position,
    this.currentStatus,
    this.stopId,
    this.currentStopSequence,
    this.recordedAt,
  });

  final String? entityId;
  final VehicleInfo? vehicle;
  final TripInfo? trip;
  final GeoPosition? position;
  final String? currentStatus;
  final String? stopId;
  final int? currentStopSequence;
  final DateTime? recordedAt;

  bool get hasValidCoordinates =>
      position?.latitude != null && position?.longitude != null;

  factory VehiclePosition.fromJson(Map<String, dynamic> json) {
    return VehiclePosition(
      entityId: json['entityId'] as String?,
      vehicle: json['vehicle'] is Map<String, dynamic>
          ? VehicleInfo.fromJson(json['vehicle'] as Map<String, dynamic>)
          : null,
      trip: json['trip'] is Map<String, dynamic>
          ? TripInfo.fromJson(json['trip'] as Map<String, dynamic>)
          : null,
      position: json['position'] is Map<String, dynamic>
          ? GeoPosition.fromJson(json['position'] as Map<String, dynamic>)
          : null,
      currentStatus: json['currentStatus'] as String?,
      stopId: json['stopId'] as String?,
      currentStopSequence: _parseInt(json['currentStopSequence']),
      recordedAt: _parseDateTime(json['recordedAt']),
    );
  }
}

class VehicleInfo {
  const VehicleInfo({this.id, this.label, this.licensePlate});

  final String? id;
  final String? label;
  final String? licensePlate;

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      id: json['id'] as String?,
      label: json['label'] as String?,
      licensePlate: json['licensePlate'] as String?,
    );
  }
}

class TripInfo {
  const TripInfo({
    this.tripId,
    this.routeId,
    this.directionId,
    this.startTime,
    this.startDate,
    this.scheduleRelationship,
  });

  final String? tripId;
  final String? routeId;
  final int? directionId;
  final String? startTime;
  final String? startDate;
  final String? scheduleRelationship;

  factory TripInfo.fromJson(Map<String, dynamic> json) {
    return TripInfo(
      tripId: json['tripId'] as String?,
      routeId: json['routeId'] as String?,
      directionId: _parseInt(json['directionId']),
      startTime: json['startTime'] as String?,
      startDate: json['startDate'] as String?,
      scheduleRelationship: json['scheduleRelationship'] as String?,
    );
  }
}

class GeoPosition {
  const GeoPosition({
    this.latitude,
    this.longitude,
    this.bearingDegrees,
    this.speedMetersPerSecond,
    this.odometerMeters,
  });

  final double? latitude;
  final double? longitude;
  final double? bearingDegrees;
  final double? speedMetersPerSecond;
  final double? odometerMeters;

  factory GeoPosition.fromJson(Map<String, dynamic> json) {
    return GeoPosition(
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      bearingDegrees: _parseDouble(json['bearingDegrees']),
      speedMetersPerSecond: _parseDouble(json['speedMetersPerSecond']),
      odometerMeters: _parseDouble(json['odometerMeters']),
    );
  }
}

double? _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

DateTime? _parseDateTime(dynamic value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}
