import 'package:material_ui/material_ui.dart';

import '../../../core/payment/payment_checkout_screen.dart';
import '../../../core/payment/payment_flow_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/loading_dots.dart';
import '../../../core/widgets/red_button.dart';
import '../../vehicles/models/vehicle.dart';
import '../controller/fines_controller.dart';
import '../data/fines_repository.dart';
import '../data/fines_repository_factory.dart';
import '../models/fine.dart';
import 'fine_card_item.dart';

/// Expanded fines section displayed inside [VehicleCard] when `(!)` is active.
class VehicleFinesPanel extends StatefulWidget {
  final Vehicle vehicle;
  final FinesRepository? repository;

  const VehicleFinesPanel({
    super.key,
    required this.vehicle,
    this.repository,
  });

  @override
  State<VehicleFinesPanel> createState() => _VehicleFinesPanelState();
}

class _VehicleFinesPanelState extends State<VehicleFinesPanel> {
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _cardRadius = 22.0;

  late final FinesController _controller;
  bool _hasLoadedOnce = false;
  String? _activeFineId;

  @override
  void initState() {
    super.initState();
    _controller = FinesController(
      widget.repository ?? createFinesRepository(),
    );
    _loadFines();
  }

  @override
  void didUpdateWidget(covariant VehicleFinesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicle.licensePlate != widget.vehicle.licensePlate) {
      _hasLoadedOnce = false;
      _loadFines();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadFines() async {
    await _controller.loadMyFines(licensePlate: widget.vehicle.licensePlate);
    if (!mounted) return;
    if (!_controller.hasError && !_hasLoadedOnce) {
      setState(() => _hasLoadedOnce = true);
    }
  }

  Future<void> _silentRefresh() async {
    await _controller.loadMyFines(licensePlate: widget.vehicle.licensePlate);
    if (!mounted) return;
    if (_controller.hasError) {
      _controller.clearError();
    } else if (!_hasLoadedOnce) {
      setState(() => _hasLoadedOnce = true);
    }
  }

  Future<void> _handlePayFine(Fine fine) async {
    if (_activeFineId != null ||
        _controller.isSubmitting ||
        _controller.isVerifyingPayment) {
      return;
    }

    setState(() => _activeFineId = fine.id);

    try {
      final paymentResult = await _controller.payFine(fine.id);
      if (!mounted) return;

      if (paymentResult == null) {
        final message = _controller.errorMessage ?? _fallbackError;
        _controller.clearError();
        showAppMessage(
          context,
          message,
          variant: AppMessageVariant.errorThreePaws,
        );
        return;
      }

      final flowResult = await Navigator.of(context).push<PaymentFlowResult>(
        MaterialPageRoute(
          builder: (_) => PaymentCheckoutScreen(
            checkoutUrl: paymentResult.checkoutUrl,
            title: 'Оплата штрафу',
          ),
        ),
      );
      if (!mounted) return;

      if (flowResult == PaymentFlowResult.returned) {
        final updated = await _controller.pollFineStatus(fine.id);
        if (!mounted) return;

        if (updated != null && updated.status == FineStatus.paid) {
          showAppMessage(context, 'Штраф успішно оплачено');
        } else if (_controller.hasError) {
          final message = _controller.errorMessage ?? _fallbackError;
          _controller.clearError();
          showAppMessage(
            context,
            message,
            variant: AppMessageVariant.errorThreePaws,
          );
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text(
                  'Оплата ще обробляється. Статус оновиться незабаром',
                  style: TextStyle(
                    color: AppColors.homeOnPrimary,
                    fontSize: 16,
                  ),
                ),
                backgroundColor: AppColors.homePrimary,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            );
        }
      } else {
        await _silentRefresh();
      }
    } finally {
      if (mounted) {
        setState(() => _activeFineId = null);
      }
    }
  }

  static int _statusSortOrder(FineStatus status) {
    switch (status) {
      case FineStatus.unpaid:
        return 0;
      case FineStatus.paid:
        return 1;
      case FineStatus.cancelled:
        return 2;
    }
  }

  List<Fine> _sortedFines(List<Fine> source) {
    final sorted = List<Fine>.from(source);
    sorted.sort((a, b) {
      final statusCmp = _statusSortOrder(
        a.status,
      ).compareTo(_statusSortOrder(b.status));
      if (statusCmp != 0) return statusCmp;
      return b.issuedAt.compareTo(a.issuedAt);
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final showInitialLoading =
            _controller.isLoading &&
            !_hasLoadedOnce &&
            _controller.fines.isEmpty;
        if (showInitialLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: LoadingDots()),
          );
        }

        final showInitialError =
            !_controller.isLoading &&
            _controller.hasError &&
            _controller.fines.isEmpty;
        if (showInitialError) {
          return _FinesErrorCard(
            radius: _cardRadius,
            message: _controller.errorMessage ?? _fallbackError,
            onRetry: _loadFines,
          );
        }

        if (_controller.fines.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(_cardRadius),
            ),
            child: const Text(
              'Штрафів для цього авто не знайдено',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 17,
                height: 1.3,
              ),
            ),
          );
        }

        final sortedFines = _sortedFines(_controller.fines);
        final isAnyActionBusy =
            _activeFineId != null ||
            _controller.isSubmitting ||
            _controller.isVerifyingPayment;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_controller.isVerifyingPayment) ...[
              const FinePaymentVerifyingBanner(),
              const SizedBox(height: 10),
            ],
            for (var i = 0; i < sortedFines.length; i++) ...[
              FineCardItem(
                key: ValueKey(sortedFines[i].id),
                fine: sortedFines[i],
                isPaying:
                    _activeFineId == sortedFines[i].id &&
                    (_controller.isSubmitting ||
                        _controller.isVerifyingPayment),
                isBusy: isAnyActionBusy,
                onPay: () => _handlePayFine(sortedFines[i]),
              ),
              if (i < sortedFines.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _FinesErrorCard extends StatelessWidget {
  final double radius;
  final String message;
  final VoidCallback onRetry;

  const _FinesErrorCard({
    required this.radius,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final retryTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 18,
          ),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.homePrimary,
              fontSize: 17,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppDimens.spaceS),
          SizedBox(
            width: 210,
            height: AppDimens.buttonHeightCompact,
            child: Theme(
              data: retryTheme,
              child: RedButton(
                text: 'Спробувати ще раз',
                compact: true,
                onPressed: onRetry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
