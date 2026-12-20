import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/payment/money_date_formatter.dart';
import '../../../core/payment/payment_checkout_screen.dart';
import '../../../core/payment/payment_flow_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/loading_dots.dart';
import '../../../core/widgets/red_button.dart';
import '../../vehicles/models/vehicle.dart';
import '../controller/parking_controller.dart';
import '../data/parking_repository.dart';
import '../data/parking_repository_factory.dart';
import '../models/parking_lot.dart';
import '../models/parking_session.dart';
import 'parking_lot_dropdown.dart';

/// Expanded parking panel displayed inside [VehicleCard] when `(P)` is active.
///
/// Renders either:
/// - **State A** (active session exists): active session summary card with live
///   countdown timer + locked street pill and extension payment form.
/// - **State B** (no active session): searchable parking lot dropdown + start
///   parking payment form.
class VehicleParkingPanel extends StatefulWidget {
  final Vehicle vehicle;
  final ParkingRepository? repository;

  const VehicleParkingPanel({
    super.key,
    required this.vehicle,
    this.repository,
  });

  @override
  State<VehicleParkingPanel> createState() => _VehicleParkingPanelState();
}

class _VehicleParkingPanelState extends State<VehicleParkingPanel> {
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _selectLotError = 'Оберіть паркувальний майданчик';
  static const _invalidDurationError =
      'Тривалість має бути від 15 хв до 24 год';
  static const _cardRadius = 22.0;
  static const _fieldRadius = 24.0;
  static const _payButtonWidth = 168.0;

  late final ParkingController _controller;
  final _minutesController = TextEditingController();

  ParkingLot? _selectedLot;
  String? _validationError;
  bool _hasLoadedOnce = false;
  bool _isFlowInProgress = false;
  bool _isRefreshingExpiry = false;

  Timer? _countdownTimer;
  DateTime? _trackedEndTimeUtc;

  @override
  void initState() {
    super.initState();
    _controller = ParkingController(
      widget.repository ?? createParkingRepository(),
    );
    _controller.addListener(_onControllerChanged);
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant VehicleParkingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicle.id != widget.vehicle.id) {
      _stopCountdownTimer();
      _selectedLot = null;
      _validationError = null;
      _hasLoadedOnce = false;
      _minutesController.clear();
      _loadInitialData();
    }
  }

  @override
  void dispose() {
    _stopCountdownTimer();
    _controller.removeListener(_onControllerChanged);
    _minutesController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final activeSession = _controller.activeSessionForVehicle(
      widget.vehicle.id,
    );
    _syncCountdownTimer(activeSession);
  }

  void _syncCountdownTimer(ParkingSession? session) {
    final endTimeUtc = session?.endTime?.toUtc();
    if (session != null &&
        endTimeUtc != null &&
        endTimeUtc.isAfter(DateTime.now().toUtc())) {
      _trackedEndTimeUtc = endTimeUtc;
      if (_countdownTimer == null || !_countdownTimer!.isActive) {
        _countdownTimer = Timer.periodic(
          const Duration(seconds: 1),
          _onCountdownTick,
        );
      }
      return;
    }

    _stopCountdownTimer();
  }

  void _stopCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _trackedEndTimeUtc = null;
  }

  void _onCountdownTick(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }

    final endTimeUtc = _trackedEndTimeUtc;
    if (endTimeUtc == null) {
      _stopCountdownTimer();
      return;
    }

    final remaining = endTimeUtc.difference(DateTime.now().toUtc());
    if (remaining <= Duration.zero) {
      _stopCountdownTimer();
      setState(() {});
      _refreshAfterExpiry();
    } else {
      setState(() {});
    }
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _controller.loadActiveSessions(vehicleId: widget.vehicle.id),
      _controller.loadLots(),
    ]);
    if (!mounted) return;

    final activeSession = _controller.activeSessionForVehicle(
      widget.vehicle.id,
    );
    _syncCountdownTimer(activeSession);

    if (!_controller.hasError || activeSession != null) {
      if (!_hasLoadedOnce) {
        setState(() => _hasLoadedOnce = true);
      }
      if (activeSession != null && _controller.hasError) {
        _controller.clearError();
      }
    }
  }

  Future<void> _silentRefreshSessions() async {
    await _controller.loadActiveSessions(vehicleId: widget.vehicle.id);
    if (!mounted) return;

    if (_controller.hasError) {
      _controller.clearError();
    } else if (!_hasLoadedOnce) {
      setState(() => _hasLoadedOnce = true);
    }

    final activeSession = _controller.activeSessionForVehicle(
      widget.vehicle.id,
    );
    _syncCountdownTimer(activeSession);
  }

  Future<void> _refreshAfterExpiry() async {
    if (_isRefreshingExpiry) return;
    _isRefreshingExpiry = true;

    try {
      await _controller.loadActiveSessions(vehicleId: widget.vehicle.id);
      if (!mounted) return;
      if (_controller.lots.isEmpty) {
        await _controller.loadLots();
        if (!mounted) return;
      }
      if (_controller.hasError) {
        _controller.clearError();
      }
    } finally {
      _isRefreshingExpiry = false;
    }
  }

  int? get _parsedMinutes {
    final raw = _minutesController.text.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  bool _isValidDuration(int? minutes) =>
      minutes != null &&
      minutes >= ParkingController.minDurationMinutes &&
      minutes <= ParkingController.maxDurationMinutes;

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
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

  Future<void> _handlePay({required ParkingSession? activeSession}) async {
    if (_isFlowInProgress ||
        _controller.isSubmitting ||
        _controller.isVerifyingPayment) {
      return;
    }

    final minutes = _parsedMinutes;
    if (activeSession == null && _selectedLot == null) {
      setState(() => _validationError = _selectLotError);
      return;
    }
    if (!_isValidDuration(minutes)) {
      setState(() => _validationError = _invalidDurationError);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _validationError = null;
      _isFlowInProgress = true;
    });

    try {
      if (activeSession != null) {
        await _runExtendFlow(activeSession, minutes!);
      } else {
        await _runStartFlow(_selectedLot!, minutes!);
      }
    } finally {
      if (mounted) {
        setState(() => _isFlowInProgress = false);
      }
    }
  }

  Future<void> _runStartFlow(ParkingLot lot, int durationMinutes) async {
    final result = await _controller.startParking(
      vehicleId: widget.vehicle.id,
      parkingLotId: lot.id,
      durationMinutes: durationMinutes,
    );
    if (!mounted) return;

    if (result == null) {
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
          checkoutUrl: result.checkoutUrl,
          title: 'Оплата паркування',
        ),
      ),
    );
    if (!mounted) return;

    if (flowResult == PaymentFlowResult.returned) {
      final updated = await _controller.pollSessionActive(result.sessionId);
      if (!mounted) return;

      if (updated != null && updated.status == ParkingSessionStatus.active) {
        _minutesController.clear();
        setState(() {
          _selectedLot = null;
          _validationError = null;
        });
        showAppMessage(context, 'Паркування активовано');
      } else if (_controller.hasError) {
        final message = _controller.errorMessage ?? _fallbackError;
        _controller.clearError();
        showAppMessage(
          context,
          message,
          variant: AppMessageVariant.errorThreePaws,
        );
      } else {
        _showSnackBar('Оплата ще обробляється. Статус оновиться незабаром');
      }
    } else {
      await _silentRefreshSessions();
    }
  }

  Future<void> _runExtendFlow(
    ParkingSession session,
    int additionalMinutes,
  ) async {
    final previousEndTime = session.endTime ?? DateTime.now().toUtc();

    final result = await _controller.extendParking(
      sessionId: session.id,
      additionalMinutes: additionalMinutes,
    );
    if (!mounted) return;

    if (result == null) {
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
          checkoutUrl: result.checkoutUrl,
          title: 'Оплата паркування',
        ),
      ),
    );
    if (!mounted) return;

    if (flowResult == PaymentFlowResult.returned) {
      final updated = await _controller.pollSessionExtended(
        session.id,
        previousEndTime,
      );
      if (!mounted) return;

      final isExtended =
          updated != null &&
          updated.endTime != null &&
          updated.endTime!.toUtc().isAfter(previousEndTime.toUtc());

      if (isExtended) {
        _minutesController.clear();
        setState(() => _validationError = null);
        showAppMessage(context, 'Паркування продовжено');
      } else if (_controller.hasError) {
        final message = _controller.errorMessage ?? _fallbackError;
        _controller.clearError();
        showAppMessage(
          context,
          message,
          variant: AppMessageVariant.errorThreePaws,
        );
      } else {
        _showSnackBar('Оплата ще обробляється. Статус оновиться незабаром');
      }
    } else {
      await _silentRefreshSessions();
    }
  }

  String _previewPriceText(int? hourlyRateKopiyok) {
    final minutes = _parsedMinutes;
    if (hourlyRateKopiyok == null || !_isValidDuration(minutes)) {
      return 'сума грн';
    }
    final kopiyok = _controller.calculatePreviewKopiyok(
      hourlyRateKopiyok,
      minutes!,
    );
    return formatKopiyok(kopiyok);
  }

  InputDecoration _minutesInputDecoration() {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      filled: true,
      fillColor: AppColors.fieldFill,
      hintText: 'тривалість парковки (у хвилинах)',
      hintStyle: const TextStyle(
        color: AppColors.hint,
        fontSize: 16.5,
      ),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      border: border(Colors.transparent, 0),
      enabledBorder: border(Colors.transparent, 0),
      disabledBorder: border(Colors.transparent, 0),
      focusedBorder: border(AppColors.homePrimary, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final activeSession = _controller.activeSessionForVehicle(
          widget.vehicle.id,
        );
        final isInitialLoading =
            (_controller.isLoadingSessions || _controller.isLoadingLots) &&
            !_hasLoadedOnce &&
            activeSession == null;

        if (isInitialLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: LoadingDots()),
          );
        }

        final isInitialError =
            !_controller.isLoadingSessions &&
            !_controller.isLoadingLots &&
            _controller.hasError &&
            !_hasLoadedOnce &&
            activeSession == null;

        if (isInitialError) {
          return _ParkingErrorCard(
            radius: _cardRadius,
            message: _controller.errorMessage ?? _fallbackError,
            onRetry: _loadInitialData,
          );
        }

        final isBusy =
            _isFlowInProgress ||
            _controller.isSubmitting ||
            _controller.isVerifyingPayment;
        final hourlyRate = activeSession != null
            ? activeSession.hourlyRateKopiyok
            : _selectedLot?.hourlyRateKopiyok;
        final minutes = _parsedMinutes;
        final showRangeHint =
            _validationError == null &&
            minutes != null &&
            !_isValidDuration(minutes);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_controller.isVerifyingPayment) ...[
              const _ParkingVerifyingBanner(),
              const SizedBox(height: 12),
            ],
            if (activeSession != null) ...[
              _ActiveParkingSessionCard(
                radius: _cardRadius,
                session: activeSession,
              ),
              const SizedBox(height: 18),
              ParkingLotDropdown(
                lots: const [],
                enabled: false,
                lockedDisplayName: activeSession.parkingLotDisplayName,
              ),
            ] else ...[
              ParkingLotDropdown(
                lots: _controller.lots,
                selectedLot: _selectedLot,
                enabled: !isBusy,
                isLoading: _controller.isLoadingLots,
                onSelected: (lot) {
                  setState(() {
                    _selectedLot = lot;
                    if (_validationError == _selectLotError) {
                      _validationError = null;
                    }
                  });
                },
              ),
            ],
            const SizedBox(height: AppDimens.spaceS),
            TextField(
              controller: _minutesController,
              enabled: !isBusy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              onChanged: (_) {
                setState(() {
                  if (_validationError == _invalidDurationError) {
                    _validationError = null;
                  }
                });
              },
              onSubmitted: (_) => _handlePay(activeSession: activeSession),
              style: const TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 17,
              ),
              decoration: _minutesInputDecoration(),
            ),
            if (_validationError != null) ...[
              const SizedBox(height: 6),
              Text(
                _validationError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.homePrimary,
                  fontSize: 14.5,
                  height: 1.2,
                ),
              ),
            ] else if (showRangeHint) ...[
              const SizedBox(height: 6),
              const Text(
                'від 15 до 1440 хв',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mapStopLabelInactive,
                  fontSize: 14,
                  height: 1.2,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              _previewPriceText(hourlyRate),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 23,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: _ParkingPayButton(
                width: _payButtonWidth,
                isLoading:
                    _controller.isSubmitting || _controller.isVerifyingPayment,
                isDisabled: isBusy,
                onPressed: () => _handlePay(activeSession: activeSession),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActiveParkingSessionCard extends StatelessWidget {
  final double radius;
  final ParkingSession session;

  const _ActiveParkingSessionCard({
    required this.radius,
    required this.session,
  });

  static String _formatTimeHm(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String _formatTimeWindow(ParkingSession session) {
    final start = session.startTime;
    final end = session.endTime;
    if (start != null && end != null) {
      return '${_formatTimeHm(start)} - ${_formatTimeHm(end)}';
    }
    if (end != null) {
      return 'до ${_formatTimeHm(end)}';
    }
    if (start != null) {
      return 'з ${_formatTimeHm(start)}';
    }
    return '';
  }

  static String _formatCountdown(Duration duration) {
    if (duration <= Duration.zero) return '00:00';
    final totalSeconds = (duration.inMilliseconds + 999) ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final timeWindow = _formatTimeWindow(session);
    final remaining = session.remainingDuration;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  session.parkingLotDisplayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.homeBodyText,
                    fontSize: 21,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: AppColors.mapTrolleybus,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  timeWindow,
                  style: const TextStyle(
                    color: AppColors.homeBodyText,
                    fontSize: 21,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatKopiyok(session.totalPaidKopiyok),
                style: const TextStyle(
                  color: AppColors.homeBodyText,
                  fontSize: 21,
                  height: 1.15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'залишилось ${_formatCountdown(remaining)}',
            style: const TextStyle(
              color: AppColors.mapStopLabelInactive,
              fontSize: 14.5,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParkingPayButton extends StatelessWidget {
  final double width;
  final bool isLoading;
  final bool isDisabled;
  final VoidCallback onPressed;

  const _ParkingPayButton({
    required this.width,
    required this.isLoading,
    required this.isDisabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading || isDisabled) {
      return SizedBox(
        width: width,
        height: AppDimens.buttonHeight,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.mapApplyDisabled,
            foregroundColor: AppColors.onPrimary,
            disabledForegroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.buttonRadius),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Neucha',
              fontSize: 22,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.onPrimary,
                  ),
                )
              : const Text('сплатити'),
        ),
      );
    }

    final payTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 22,
          ),
        ),
      ),
    );

    return SizedBox(
      width: width,
      child: Theme(
        data: payTheme,
        child: RedButton(
          text: 'сплатити',
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _ParkingVerifyingBanner extends StatelessWidget {
  const _ParkingVerifyingBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.homePrimary.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.homePrimary,
            ),
          ),
          SizedBox(width: 10),
          Text(
            'Перевіряємо оплату...',
            style: TextStyle(
              color: AppColors.homePrimary,
              fontSize: 16,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParkingErrorCard extends StatelessWidget {
  final double radius;
  final String message;
  final VoidCallback onRetry;

  const _ParkingErrorCard({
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
