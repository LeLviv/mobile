import 'package:material_ui/material_ui.dart';

import '../../../core/payment/widgets/payment_ui_components.dart';
import '../../../core/theme/app_colors.dart';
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

  const VehicleFinesPanel({super.key, required this.vehicle, this.repository});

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
    _controller = FinesController(widget.repository ?? createFinesRepository());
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
      await executeFinePaymentFlow(
        context: context,
        controller: _controller,
        fine: fine,
        isMounted: () => mounted,
        onCancelled: _silentRefresh,
      );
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
      final statusCmp = _statusSortOrder(a.status)
          .compareTo(_statusSortOrder(b.status));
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
          return const PaymentLoadingState();
        }

        final showInitialError =
            !_controller.isLoading &&
            _controller.hasError &&
            _controller.fines.isEmpty;
        if (showInitialError) {
          return PaymentErrorRetryCard(
            borderRadius: _cardRadius,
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
