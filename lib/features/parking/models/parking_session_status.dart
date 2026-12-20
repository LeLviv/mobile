enum ParkingSessionStatus {
  pending('PENDING', 'Очікує оплати'),
  active('ACTIVE', 'Активне'),
  expired('EXPIRED', 'Завершено'),
  cancelled('CANCELLED', 'Скасовано');

  final String apiValue;
  final String label;

  const ParkingSessionStatus(this.apiValue, this.label);

  static ParkingSessionStatus? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw.trim().toUpperCase()) {
      case 'PENDING':
        return ParkingSessionStatus.pending;
      case 'ACTIVE':
        return ParkingSessionStatus.active;
      case 'EXPIRED':
        return ParkingSessionStatus.expired;
      case 'CANCELLED':
        return ParkingSessionStatus.cancelled;
      default:
        return null;
    }
  }

  static ParkingSessionStatus fromApi(String? raw) =>
      tryParse(raw) ?? ParkingSessionStatus.pending;
}
