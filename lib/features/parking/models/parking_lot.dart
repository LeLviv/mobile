class ParkingLot {
  final int id;
  final String displayName;
  final String street;
  final String? locator;
  final int zone;
  final int hourlyRateKopiyok;
  final String openingHours;
  final double lat;
  final double lon;

  const ParkingLot({
    required this.id,
    required this.displayName,
    required this.street,
    this.locator,
    required this.zone,
    required this.hourlyRateKopiyok,
    required this.openingHours,
    required this.lat,
    required this.lon,
  });

  factory ParkingLot.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    final displayName = json['displayName'] as String?;
    final rawStreet = json['street'] as String?;
    final rawLocator = json['locator'] as String?;
    final zone = (json['zone'] as num?)?.toInt();
    final hourlyRateKopiyok = (json['hourlyRateKopiyok'] as num?)?.toInt();
    final rawOpeningHours = json['openingHours'] as String?;
    final lat = (json['lat'] as num?)?.toDouble();
    final lon = (json['lon'] as num?)?.toDouble();

    if (id == null ||
        displayName == null ||
        displayName.isEmpty ||
        zone == null ||
        hourlyRateKopiyok == null ||
        lat == null ||
        lon == null) {
      throw const FormatException(
        'ParkingLot: missing or invalid required fields',
      );
    }

    return ParkingLot(
      id: id,
      displayName: displayName,
      street: rawStreet ?? '',
      locator: (rawLocator != null && rawLocator.isNotEmpty)
          ? rawLocator
          : null,
      zone: zone,
      hourlyRateKopiyok: hourlyRateKopiyok,
      openingHours: rawOpeningHours ?? '',
      lat: lat,
      lon: lon,
    );
  }

  ParkingLot copyWith({
    int? id,
    String? displayName,
    String? street,
    String? locator,
    bool clearLocator = false,
    int? zone,
    int? hourlyRateKopiyok,
    String? openingHours,
    double? lat,
    double? lon,
  }) => ParkingLot(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    street: street ?? this.street,
    locator: clearLocator ? null : (locator ?? this.locator),
    zone: zone ?? this.zone,
    hourlyRateKopiyok: hourlyRateKopiyok ?? this.hourlyRateKopiyok,
    openingHours: openingHours ?? this.openingHours,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingLot &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          displayName == other.displayName &&
          street == other.street &&
          locator == other.locator &&
          zone == other.zone &&
          hourlyRateKopiyok == other.hourlyRateKopiyok &&
          openingHours == other.openingHours &&
          lat == other.lat &&
          lon == other.lon;

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    street,
    locator,
    zone,
    hourlyRateKopiyok,
    openingHours,
    lat,
    lon,
  );
}
