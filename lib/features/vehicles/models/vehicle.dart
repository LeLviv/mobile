import '../../../core/payment/money_date_formatter.dart';

class Vehicle {
  final String id;
  final String licensePlate;
  final String? label;
  final DateTime createdAt;

  const Vehicle({
    required this.id,
    required this.licensePlate,
    this.label,
    required this.createdAt,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final licensePlate = json['licensePlate'] as String?;
    final rawLabel = json['label'] as String?;
    final rawCreatedAt = json['createdAt'] as String?;
    final createdAt = tryParseUtcToLocal(rawCreatedAt);

    final id = rawId?.toString();
    if (id == null ||
        id.isEmpty ||
        licensePlate == null ||
        licensePlate.isEmpty ||
        createdAt == null) {
      throw const FormatException(
        'Vehicle: invalid id, licensePlate or createdAt',
      );
    }

    return Vehicle(
      id: id,
      licensePlate: licensePlate,
      label: (rawLabel != null && rawLabel.isNotEmpty) ? rawLabel : null,
      createdAt: createdAt,
    );
  }

  Vehicle copyWith({
    String? id,
    String? licensePlate,
    String? label,
    bool clearLabel = false,
    DateTime? createdAt,
  }) => Vehicle(
    id: id ?? this.id,
    licensePlate: licensePlate ?? this.licensePlate,
    label: clearLabel ? null : (label ?? this.label),
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vehicle &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          licensePlate == other.licensePlate &&
          label == other.label &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, licensePlate, label, createdAt);
}
