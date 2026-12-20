import '../../../core/payment/money_date_formatter.dart';

class Leocard {
  final String id;
  final String cardNumber;
  final String? label;
  final int balanceKopiyok;
  final DateTime createdAt;

  const Leocard({
    required this.id,
    required this.cardNumber,
    this.label,
    required this.balanceKopiyok,
    required this.createdAt,
  });

  factory Leocard.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final cardNumber = json['cardNumber'] as String?;
    final rawLabel = json['label'] as String?;
    final rawBalance = json['balanceKopiyok'] as num?;
    final rawCreatedAt = json['createdAt'] as String?;
    final createdAt = tryParseUtcToLocal(rawCreatedAt);

    final id = rawId?.toString();
    if (id == null ||
        id.isEmpty ||
        cardNumber == null ||
        cardNumber.isEmpty ||
        rawBalance == null ||
        createdAt == null) {
      throw const FormatException(
        'Leocard: invalid id, cardNumber, balanceKopiyok or createdAt',
      );
    }

    return Leocard(
      id: id,
      cardNumber: cardNumber,
      label: (rawLabel != null && rawLabel.isNotEmpty) ? rawLabel : null,
      balanceKopiyok: rawBalance.toInt(),
      createdAt: createdAt,
    );
  }

  Leocard copyWith({
    String? id,
    String? cardNumber,
    String? label,
    bool clearLabel = false,
    int? balanceKopiyok,
    DateTime? createdAt,
  }) => Leocard(
    id: id ?? this.id,
    cardNumber: cardNumber ?? this.cardNumber,
    label: clearLabel ? null : (label ?? this.label),
    balanceKopiyok: balanceKopiyok ?? this.balanceKopiyok,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Leocard &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          cardNumber == other.cardNumber &&
          label == other.label &&
          balanceKopiyok == other.balanceKopiyok &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, cardNumber, label, balanceKopiyok, createdAt);
}
