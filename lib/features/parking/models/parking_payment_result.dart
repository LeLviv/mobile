class ParkingPaymentResult {
  final String sessionId;
  final String orderId;
  final String paymentId;
  final String checkoutUrl;
  final int amountKopiyok;
  final int durationMinutes;

  const ParkingPaymentResult({
    required this.sessionId,
    required this.orderId,
    required this.paymentId,
    required this.checkoutUrl,
    required this.amountKopiyok,
    required this.durationMinutes,
  });

  factory ParkingPaymentResult.fromJson(Map<String, dynamic> json) {
    final sessionId = json['sessionId']?.toString();
    final orderId = json['orderId']?.toString();
    final paymentId = json['paymentId']?.toString();
    final checkoutUrl = json['checkoutUrl'] as String?;
    final amountKopiyok = (json['amountKopiyok'] as num?)?.toInt();
    final durationMinutes = (json['durationMinutes'] as num?)?.toInt();

    if (sessionId == null ||
        sessionId.isEmpty ||
        orderId == null ||
        orderId.isEmpty ||
        paymentId == null ||
        paymentId.isEmpty ||
        checkoutUrl == null ||
        checkoutUrl.isEmpty ||
        amountKopiyok == null ||
        durationMinutes == null) {
      throw const FormatException(
        'ParkingPaymentResult: missing or invalid required fields',
      );
    }

    return ParkingPaymentResult(
      sessionId: sessionId,
      orderId: orderId,
      paymentId: paymentId,
      checkoutUrl: checkoutUrl,
      amountKopiyok: amountKopiyok,
      durationMinutes: durationMinutes,
    );
  }

  ParkingPaymentResult copyWith({
    String? sessionId,
    String? orderId,
    String? paymentId,
    String? checkoutUrl,
    int? amountKopiyok,
    int? durationMinutes,
  }) => ParkingPaymentResult(
    sessionId: sessionId ?? this.sessionId,
    orderId: orderId ?? this.orderId,
    paymentId: paymentId ?? this.paymentId,
    checkoutUrl: checkoutUrl ?? this.checkoutUrl,
    amountKopiyok: amountKopiyok ?? this.amountKopiyok,
    durationMinutes: durationMinutes ?? this.durationMinutes,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParkingPaymentResult &&
          runtimeType == other.runtimeType &&
          sessionId == other.sessionId &&
          orderId == other.orderId &&
          paymentId == other.paymentId &&
          checkoutUrl == other.checkoutUrl &&
          amountKopiyok == other.amountKopiyok &&
          durationMinutes == other.durationMinutes;

  @override
  int get hashCode => Object.hash(
    sessionId,
    orderId,
    paymentId,
    checkoutUrl,
    amountKopiyok,
    durationMinutes,
  );
}
