import '../../../core/payment/money_date_formatter.dart';
import 'fine_enums.dart';

export 'fine_enums.dart';

class Fine {
  final String id;
  final String fineNumber;
  final FineType fineType;
  final String? licensePlate;
  final FineStatus status;
  final int originalAmountKopiyok;
  final int payableAmountKopiyok;
  final bool discountActive;
  final DateTime? discountUntil;
  final String violationTitle;
  final String? violationDetails;
  final String? articleCode;
  final String? location;
  final DateTime issuedAt;
  final DateTime? dueDate;
  final DateTime? paidAt;

  const Fine({
    required this.id,
    required this.fineNumber,
    required this.fineType,
    this.licensePlate,
    required this.status,
    required this.originalAmountKopiyok,
    required this.payableAmountKopiyok,
    required this.discountActive,
    this.discountUntil,
    required this.violationTitle,
    this.violationDetails,
    this.articleCode,
    this.location,
    required this.issuedAt,
    this.dueDate,
    this.paidAt,
  });

  factory Fine.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final fineNumber = json['fineNumber'] as String?;
    final rawFineType = json['fineType'] as String?;
    final rawStatus = json['status'] as String?;
    final status = FineStatus.tryParse(rawStatus);
    final originalAmountKopiyok =
        (json['originalAmountKopiyok'] as num?)?.toInt();
    final payableAmountKopiyok =
        (json['payableAmountKopiyok'] as num?)?.toInt();
    final discountActive = json['discountActive'] as bool? ?? false;
    final violationTitle = json['violationTitle'] as String?;
    final issuedAt = tryParseUtcToLocal(json['issuedAt'] as String?);

    if (id == null ||
        id.isEmpty ||
        fineNumber == null ||
        fineNumber.isEmpty ||
        status == null ||
        originalAmountKopiyok == null ||
        payableAmountKopiyok == null ||
        violationTitle == null ||
        violationTitle.isEmpty ||
        issuedAt == null) {
      throw const FormatException(
        'Fine: missing or invalid required fields',
      );
    }

    return Fine(
      id: id,
      fineNumber: fineNumber,
      fineType: FineType.fromApi(rawFineType),
      licensePlate: _nonEmptyOrNull(json['licensePlate'] as String?),
      status: status,
      originalAmountKopiyok: originalAmountKopiyok,
      payableAmountKopiyok: payableAmountKopiyok,
      discountActive: discountActive,
      discountUntil: tryParseUtcToLocal(json['discountUntil'] as String?),
      violationTitle: violationTitle,
      violationDetails: _nonEmptyOrNull(json['violationDetails'] as String?),
      articleCode: _nonEmptyOrNull(json['articleCode'] as String?),
      location: _nonEmptyOrNull(json['location'] as String?),
      issuedAt: issuedAt,
      dueDate: tryParseUtcToLocal(json['dueDate'] as String?),
      paidAt: tryParseUtcToLocal(json['paidAt'] as String?),
    );
  }

  static String? _nonEmptyOrNull(String? value) {
    if (value == null || value.isEmpty) return null;
    return value;
  }

  Fine copyWith({
    String? id,
    String? fineNumber,
    FineType? fineType,
    String? licensePlate,
    bool clearLicensePlate = false,
    FineStatus? status,
    int? originalAmountKopiyok,
    int? payableAmountKopiyok,
    bool? discountActive,
    DateTime? discountUntil,
    bool clearDiscountUntil = false,
    String? violationTitle,
    String? violationDetails,
    bool clearViolationDetails = false,
    String? articleCode,
    bool clearArticleCode = false,
    String? location,
    bool clearLocation = false,
    DateTime? issuedAt,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? paidAt,
    bool clearPaidAt = false,
  }) => Fine(
    id: id ?? this.id,
    fineNumber: fineNumber ?? this.fineNumber,
    fineType: fineType ?? this.fineType,
    licensePlate: clearLicensePlate
        ? null
        : (licensePlate ?? this.licensePlate),
    status: status ?? this.status,
    originalAmountKopiyok: originalAmountKopiyok ?? this.originalAmountKopiyok,
    payableAmountKopiyok: payableAmountKopiyok ?? this.payableAmountKopiyok,
    discountActive: discountActive ?? this.discountActive,
    discountUntil: clearDiscountUntil
        ? null
        : (discountUntil ?? this.discountUntil),
    violationTitle: violationTitle ?? this.violationTitle,
    violationDetails: clearViolationDetails
        ? null
        : (violationDetails ?? this.violationDetails),
    articleCode: clearArticleCode ? null : (articleCode ?? this.articleCode),
    location: clearLocation ? null : (location ?? this.location),
    issuedAt: issuedAt ?? this.issuedAt,
    dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
    paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fine &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          fineNumber == other.fineNumber &&
          fineType == other.fineType &&
          licensePlate == other.licensePlate &&
          status == other.status &&
          originalAmountKopiyok == other.originalAmountKopiyok &&
          payableAmountKopiyok == other.payableAmountKopiyok &&
          discountActive == other.discountActive &&
          discountUntil == other.discountUntil &&
          violationTitle == other.violationTitle &&
          violationDetails == other.violationDetails &&
          articleCode == other.articleCode &&
          location == other.location &&
          issuedAt == other.issuedAt &&
          dueDate == other.dueDate &&
          paidAt == other.paidAt;

  @override
  int get hashCode => Object.hash(
    id,
    fineNumber,
    fineType,
    licensePlate,
    status,
    originalAmountKopiyok,
    payableAmountKopiyok,
    discountActive,
    discountUntil,
    violationTitle,
    violationDetails,
    articleCode,
    location,
    issuedAt,
    dueDate,
    paidAt,
  );
}
