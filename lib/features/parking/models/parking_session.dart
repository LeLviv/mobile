import '../../../core/payment/money_date_formatter.dart';
import 'parking_session_status.dart';

export 'parking_session_status.dart';

class ParkingSession {
  final String id;
  final String? vehicleId;
  final String licensePlate;
  final String? vehicleLabel;
  final int parkingLotId;
  final String parkingLotDisplayName;
  final int zone;
  final int hourlyRateKopiyok;
  final ParkingSessionStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final int totalPaidKopiyok;

  const ParkingSession({
    required this.id,
    this.vehicleId,
    required this.licensePlate,
    this.vehicleLabel,
    required this.parkingLotId,
    required this.parkingLotDisplayName,
    required this.zone,
    required this.hourlyRateKopiyok,
    required this.status,
    this.startTime,
    this.endTime,
    required this.totalPaidKopiyok,
  });

  bool get isEffectivelyActive =>
      status == ParkingSessionStatus.active &&
      endTime != null &&
      endTime!.toUtc().isAfter(DateTime.now().toUtc());

  Duration get remainingDuration {
    if (status != ParkingSessionStatus.active || endTime == null) {
      return Duration.zero;
    }
    final remaining = endTime!.toUtc().difference(DateTime.now().toUtc());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  factory ParkingSession.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final rawVehicleId = json['vehicleId']?.toString();
    final licensePlate = json['licensePlate'] as String?;
    final rawVehicleLabel = json['vehicleLabel'] as String?;
    final parkingLotId = (json['parkingLotId'] as num?)?.toInt();
    final parkingLotDisplayName = json['parkingLotDisplayName'] as String?;
    final zone = (json['zone'] as num?)?.toInt();
    final hourlyRateKopiyok = (json['hourlyRateKopiyok'] as num?)?.toInt();
    final status = ParkingSessionStatus.tryParse(json['status'] as String?);
    final totalPaidKopiyok = (json['totalPaidKopiyok'] as num?)?.toInt();

    if (id == null ||
        id.isEmpty ||
        licensePlate == null ||
        licensePlate.isEmpty ||
        parkingLotId == null ||
        parkingLotDisplayName == null ||
        parkingLotDisplayName.isEmpty ||
        zone == null ||
        hourlyRateKopiyok == null ||
        status == null ||
        totalPaidKopiyok == null) {
      throw const FormatException(
        'ParkingSession: missing or invalid required fields',
      );
    }

    return ParkingSession(
      id: id,
      vehicleId: _nonEmptyOrNull(rawVehicleId),
      licensePlate: licensePlate,
      vehicleLabel: _nonEmptyOrNull(rawVehicleLabel),
      parkingLotId: parkingLotId,
      parkingLotDisplayName: parkingLotDisplayName,
      zone: zone,
      hourlyRateKopiyok: hourlyRateKopiyok,
      status: status,
      startTime: tryParseUtcToLocal(json['startTime'] as String?),
      endTime: tryParseUtcToLocal(json['endTime'] as String?),
      totalPaidKopiyok: totalPaidKopiyok,
    );
  }

  static String? _nonEmptyOrNull(String? value) {
    if (value == null || value.isEmpty) return null;
    return value;
  }

  ParkingSession copyWith({
    String? id,
    String? vehicleId,
    bool clearVehicleId = false,
    String? licensePlate,
    String? vehicleLabel,
    bool clearVehicleLabel = false,
    int? parkingLotId,
    String? parkingLotDisplayName,
    int? zone,
    int? hourlyRateKopiyok,
    ParkingSessionStatus? status,
    DateTime? startTime,
    bool clearStartTime = false,
    DateTime? endTime,
    bool clearEndTime = false,
    int? totalPaidKopiyok,
  }) => ParkingSession(
    id: id ?? this.id,
    vehicleId: clearVehicleId ? null : (vehicleId ?? this.vehicleId),
    licensePlate: licensePlate ?? this.licensePlate,
    vehicleLabel: clearVehicleLabel
        ? null
        : (vehicleLabel ?? this.vehicleLabel),
    parkingLotId: parkingLotId ?? this.parkingLotId,
    parkingLotDisplayName: parkingLotDisplayName ?? this.parkingLotDisplayName,
    zone: zone ?? this.zone,
    hourlyRateKopiyok: hourlyRateKopiyok ?? this.hourlyRateKopiyok,
    status: status ?? this.status,
    startTime: clearStartTime ? null : (startTime ?? this.startTime),
    endTime: clearEndTime ? null : (endTime ?? this.endTime),
    totalPaidKopiyok: totalPaidKopiyok ?? this.totalPaidKopiyok,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          vehicleId == other.vehicleId &&
          licensePlate == other.licensePlate &&
          vehicleLabel == other.vehicleLabel &&
          parkingLotId == other.parkingLotId &&
          parkingLotDisplayName == other.parkingLotDisplayName &&
          zone == other.zone &&
          hourlyRateKopiyok == other.hourlyRateKopiyok &&
          status == other.status &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          totalPaidKopiyok == other.totalPaidKopiyok;

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    licensePlate,
    vehicleLabel,
    parkingLotId,
    parkingLotDisplayName,
    zone,
    hourlyRateKopiyok,
    status,
    startTime,
    endTime,
    totalPaidKopiyok,
  );
}
