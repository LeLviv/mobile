class LeocardTopupResult {
  final String topupId;
  final String paymentId;
  final String checkoutUrl;
  final int amountKopiyok;

  const LeocardTopupResult({
    required this.topupId,
    required this.paymentId,
    required this.checkoutUrl,
    required this.amountKopiyok,
  });

  factory LeocardTopupResult.fromJson(Map<String, dynamic> json) {
    final topupId = json['topupId']?.toString();
    final paymentId = json['paymentId']?.toString();
    final checkoutUrl = json['checkoutUrl'] as String?;
    final rawAmount = json['amountKopiyok'] as num?;

    if (topupId == null ||
        topupId.isEmpty ||
        paymentId == null ||
        paymentId.isEmpty ||
        checkoutUrl == null ||
        checkoutUrl.isEmpty ||
        rawAmount == null) {
      throw const FormatException(
        'LeocardTopupResult: invalid topupId, paymentId, checkoutUrl or amountKopiyok',
      );
    }

    return LeocardTopupResult(
      topupId: topupId,
      paymentId: paymentId,
      checkoutUrl: checkoutUrl,
      amountKopiyok: rawAmount.toInt(),
    );
  }

  LeocardTopupResult copyWith({
    String? topupId,
    String? paymentId,
    String? checkoutUrl,
    int? amountKopiyok,
  }) => LeocardTopupResult(
    topupId: topupId ?? this.topupId,
    paymentId: paymentId ?? this.paymentId,
    checkoutUrl: checkoutUrl ?? this.checkoutUrl,
    amountKopiyok: amountKopiyok ?? this.amountKopiyok,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeocardTopupResult &&
          runtimeType == other.runtimeType &&
          topupId == other.topupId &&
          paymentId == other.paymentId &&
          checkoutUrl == other.checkoutUrl &&
          amountKopiyok == other.amountKopiyok;

  @override
  int get hashCode =>
      Object.hash(topupId, paymentId, checkoutUrl, amountKopiyok);
}
