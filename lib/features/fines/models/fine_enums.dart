enum FineStatus {
  unpaid('UNPAID', 'Не оплачено'),
  paid('PAID', 'Оплачено'),
  cancelled('CANCELLED', 'Скасовано');

  final String apiValue;
  final String label;

  const FineStatus(this.apiValue, this.label);

  static FineStatus? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw.trim().toUpperCase()) {
      case 'UNPAID':
        return FineStatus.unpaid;
      case 'PAID':
        return FineStatus.paid;
      case 'CANCELLED':
        return FineStatus.cancelled;
      default:
        return null;
    }
  }
}

enum FineType {
  parking('PARKING', 'Паркування'),
  trafficRules('TRAFFIC_RULES', 'Порушення ПДР'),
  publicTransport('PUBLIC_TRANSPORT', 'Громадський транспорт'),
  other('OTHER', 'Інше');

  final String apiValue;
  final String label;

  const FineType(this.apiValue, this.label);

  static FineType? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw.trim().toUpperCase()) {
      case 'PARKING':
        return FineType.parking;
      case 'TRAFFIC_RULES':
        return FineType.trafficRules;
      case 'PUBLIC_TRANSPORT':
        return FineType.publicTransport;
      case 'OTHER':
        return FineType.other;
      default:
        return null;
    }
  }

  static FineType fromApi(String? raw) => tryParse(raw) ?? FineType.other;
}
