class FinePaymentResult {
  final String paymentId;
  final String checkoutUrl;
  final int amountKopiyok;
  final bool discountApplied;

  const FinePaymentResult({
    required this.paymentId,
    required this.checkoutUrl,
    required this.amountKopiyok,
    required this.discountApplied,
  });

  factory FinePaymentResult.fromJson(Map<String, dynamic> json) {
    final paymentId = json['paymentId']?.toString();
    final checkoutUrl = json['checkoutUrl'] as String?;
    final amountKopiyok = (json['amountKopiyok'] as num?)?.toInt();
    final discountApplied = json['discountApplied'] as bool? ?? false;

    if (paymentId == null ||
        paymentId.isEmpty ||
        checkoutUrl == null ||
        checkoutUrl.isEmpty ||
        amountKopiyok == null) {
      throw const FormatException(
        'FinePaymentResult: invalid paymentId, checkoutUrl or amountKopiyok',
      );
    }

    return FinePaymentResult(
      paymentId: paymentId,
      checkoutUrl: checkoutUrl,
      amountKopiyok: amountKopiyok,
      discountApplied: discountApplied,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinePaymentResult &&
          runtimeType == other.runtimeType &&
          paymentId == other.paymentId &&
          checkoutUrl == other.checkoutUrl &&
          amountKopiyok == other.amountKopiyok &&
          discountApplied == other.discountApplied;

  @override
  int get hashCode =>
      Object.hash(paymentId, checkoutUrl, amountKopiyok, discountApplied);
}
