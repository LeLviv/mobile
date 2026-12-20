import 'package:material_ui/material_ui.dart';

import '../../../core/payment/money_date_formatter.dart';
import '../../../core/payment/widgets/payment_ui_components.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../controller/fines_controller.dart';
import '../models/fine.dart';
import '../models/fine_payment_result.dart';

typedef FinePaymentVerifyingBanner = PaymentVerifyingBanner;

/// Shared fine checkout & status verification flow used by [VehicleFinesPanel]
/// and [FineLookupSheet].
Future<void> executeFinePaymentFlow({
  required BuildContext context,
  required FinesController controller,
  required Fine fine,
  required bool Function() isMounted,
  required Future<void> Function() onCancelled,
  ValueChanged<Fine?>? onPollCompleted,
}) {
  return runPaymentCheckoutFlow<FinePaymentResult, Fine?>(
    context: context,
    isMounted: isMounted,
    initiatePayment: () => controller.payFine(fine.id),
    checkoutUrlOf: (result) => result.checkoutUrl,
    checkoutTitle: 'Оплата штрафу',
    verifyPayment: (_) => controller.pollFineStatus(fine.id),
    onPollCompleted: onPollCompleted,
    isPaymentConfirmed: (updated) =>
        updated != null && updated.status == FineStatus.paid,
    hasError: () => controller.hasError,
    getErrorMessage: () => controller.errorMessage,
    clearError: controller.clearError,
    confirmedMessage: 'Штраф успішно оплачено',
    onCancelled: onCancelled,
  );
}

/// Formats a [DateTime] into `dd.MM.yyyy` in local time.
String formatFineDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString().padLeft(4, '0');
  return '$day.$month.$year';
}

/// Reusable white rounded card representing a single [Fine].
class FineCardItem extends StatelessWidget {
  final Fine fine;
  final VoidCallback? onPay;
  final bool isPaying;
  final bool isBusy;
  final bool showContextInfo;

  const FineCardItem({
    super.key,
    required this.fine,
    this.onPay,
    this.isPaying = false,
    this.isBusy = false,
    this.showContextInfo = false,
  });

  static const _cardRadius = 22.0;
  static const _payButtonWidth = 140.0;

  @override
  Widget build(BuildContext context) {
    final isUnpaid = fine.status == FineStatus.unpaid;
    final deadlineDate = fine.discountActive
        ? (fine.discountUntil ?? fine.dueDate)
        : fine.dueDate;
    final showDiscountAmount =
        fine.discountActive &&
        fine.originalAmountKopiyok > fine.payableAmountKopiyok;

    final metaParts = <String>[
      '№ ${fine.fineNumber}',
      if (fine.articleCode != null) fine.articleCode!,
    ];

    final contextParts = <String>[
      if (showContextInfo) fine.fineType.label,
      if (showContextInfo && fine.licensePlate != null) fine.licensePlate!,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatFineDate(fine.issuedAt),
                      style: const TextStyle(
                        color: AppColors.homeBodyText,
                        fontSize: 22,
                        height: 1.15,
                      ),
                    ),
                    if (isUnpaid && deadlineDate != null) ...[
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'сплатити до ${formatFineDate(deadlineDate)}',
                            style: const TextStyle(
                              color: AppColors.homeBodyText,
                              fontSize: 20,
                              height: 1.15,
                            ),
                          ),
                          if (fine.discountActive) const _DiscountBadge(),
                        ],
                      ),
                    ] else if (isUnpaid && fine.discountActive) ...[
                      const SizedBox(height: 4),
                      const _DiscountBadge(),
                    ] else if (fine.status == FineStatus.paid &&
                        fine.paidAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'оплачено ${formatFineDate(fine.paidAt!)}',
                        style: const TextStyle(
                          color: AppColors.mapStopLabelInactive,
                          fontSize: 16,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isUnpaid) ...[
                const SizedBox(width: 8),
                _FineStatusChip(status: fine.status),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            fine.violationTitle,
            style: const TextStyle(
              color: AppColors.homeBodyText,
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            metaParts.join(' • '),
            style: TextStyle(
              color: AppColors.homeBodyText.withValues(alpha: 0.78),
              fontSize: 14.5,
              height: 1.3,
            ),
          ),
          if (contextParts.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              contextParts.join(' • '),
              style: TextStyle(
                color: AppColors.homeBodyText.withValues(alpha: 0.78),
                fontSize: 14.5,
                height: 1.3,
              ),
            ),
          ],
          if (fine.location != null) ...[
            const SizedBox(height: 4),
            Text(
              'Адреса: ${fine.location!}',
              style: TextStyle(
                color: AppColors.homeBodyText.withValues(alpha: 0.82),
                fontSize: 14.5,
                height: 1.3,
              ),
            ),
          ],
          if (fine.violationDetails != null) ...[
            const SizedBox(height: 8),
            Text(
              fine.violationDetails!,
              style: const TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 14.5,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatKopiyok(fine.payableAmountKopiyok),
                      style: const TextStyle(
                        color: AppColors.homeBodyText,
                        fontSize: 22,
                        height: 1.1,
                      ),
                    ),
                    if (showDiscountAmount)
                      Text(
                        formatKopiyok(fine.originalAmountKopiyok),
                        style: const TextStyle(
                          color: AppColors.mapStopLabelInactive,
                          fontSize: 15,
                          height: 1.1,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.mapStopLabelInactive,
                        ),
                      ),
                  ],
                ),
              ),
              if (isUnpaid) ...[
                const SizedBox(width: 12),
                PaymentActionButton(
                  text: 'сплатити',
                  width: _payButtonWidth,
                  isLoading: isPaying,
                  isDisabled: isBusy || onPay == null,
                  fontSize: 21,
                  elevation: 0,
                  shadowColor: null,
                  horizontalPadding: 18,
                  disabledHorizontalPadding: 16,
                  spinnerSize: 18,
                  onPressed: onPay,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.homePrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
      ),
      child: const Text(
        '-50%',
        style: TextStyle(
          color: AppColors.homePrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          height: 1.15,
        ),
      ),
    );
  }
}

class _FineStatusChip extends StatelessWidget {
  final FineStatus status;

  const _FineStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final isPaid = status == FineStatus.paid;
    final backgroundColor = isPaid
        ? AppColors.mapTrolleybus.withValues(alpha: 0.16)
        : AppColors.grey.withValues(alpha: 0.55);
    final foregroundColor = isPaid
        ? Color.lerp(AppColors.mapTrolleybus, AppColors.homeBodyText, 0.42)!
        : AppColors.mapStopLabelInactive;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.15,
        ),
      ),
    );
  }
}
