import 'package:material_ui/material_ui.dart';

import '../../../core/payment/payment_checkout_screen.dart';
import '../../../core/payment/payment_flow_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/loading_dots.dart';
import '../../../core/widgets/red_button.dart';
import '../controller/fines_controller.dart';
import '../data/fines_repository.dart';
import '../data/fines_repository_factory.dart';
import '../models/fine.dart';
import 'fine_card_item.dart';

/// Opens [FineLookupSheet] as a modal bottom sheet.
Future<void> showFineLookupSheet(
  BuildContext context, {
  FinesRepository? repository,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FineLookupSheet(repository: repository),
  );
}

/// Compact bottom sheet for looking up any fine by its number and paying it.
class FineLookupSheet extends StatefulWidget {
  final FinesRepository? repository;

  const FineLookupSheet({
    super.key,
    this.repository,
  });

  @override
  State<FineLookupSheet> createState() => _FineLookupSheetState();
}

class _FineLookupSheetState extends State<FineLookupSheet> {
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _cardRadius = 22.0;

  late final FinesController _controller;
  final _numberController = TextEditingController();

  Fine? _lastFoundFine;
  String? _lookupError;
  bool _isSearching = false;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    _controller = FinesController(
      widget.repository ?? createFinesRepository(),
    );
  }

  @override
  void dispose() {
    _numberController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    if (_isSearching ||
        _isPaying ||
        _controller.isSubmitting ||
        _controller.isVerifyingPayment) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSearching = true;
      _lookupError = null;
      _lastFoundFine = null;
    });

    try {
      final found = await _controller.lookupByNumber(_numberController.text);
      if (!mounted) return;

      if (found != null) {
        setState(() {
          _lastFoundFine = found;
          _lookupError = null;
        });
      } else {
        final message = _controller.errorMessage ?? _fallbackError;
        _controller.clearError();
        setState(() => _lookupError = message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  Future<void> _handlePayFine(Fine fine) async {
    if (_isPaying ||
        _isSearching ||
        _controller.isSubmitting ||
        _controller.isVerifyingPayment) {
      return;
    }

    setState(() => _isPaying = true);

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

        if (updated != null) {
          setState(() => _lastFoundFine = updated);
        }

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
        final refreshed = await _controller.lookupByNumber(fine.fineNumber);
        if (!mounted) return;
        if (refreshed != null) {
          setState(() => _lastFoundFine = refreshed);
        } else if (_controller.hasError) {
          _controller.clearError();
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isPaying = false);
      }
    }
  }

  InputDecoration _inputDecoration({required bool hasText}) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      filled: true,
      fillColor: AppColors.fieldFill,
      hintText: 'введіть номер постанови/штрафу',
      hintStyle: const TextStyle(
        color: AppColors.hint,
        fontSize: 16,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 14,
      ),
      suffixIcon: hasText
          ? IconButton(
              onPressed: _isSearching || _isPaying
                  ? null
                  : () {
                      _numberController.clear();
                      setState(() {});
                    },
              tooltip: 'Очистити',
              icon: const Icon(
                Icons.close_rounded,
                size: 20,
                color: AppColors.hint,
              ),
            )
          : null,
      border: border(Colors.transparent, 0),
      enabledBorder: border(Colors.transparent, 0),
      disabledBorder: border(Colors.transparent, 0),
      focusedBorder: border(AppColors.homePrimary, 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.homeBackground,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimens.mapSheetRadius),
            ),
          ),
          child: SafeArea(
            top: false,
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final displayedFine =
                    _controller.lookedUpFine ?? _lastFoundFine;
                final isBusy =
                    _isSearching ||
                    _isPaying ||
                    _controller.isSubmitting ||
                    _controller.isVerifyingPayment;

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.homeScreenPadding,
                    AppDimens.mapSheetPaddingTop,
                    AppDimens.homeScreenPadding,
                    AppDimens.mapSheetPaddingBottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: AppDimens.mapSheetHandleWidth,
                          height: AppDimens.mapSheetHandleHeight,
                          decoration: BoxDecoration(
                            color: AppColors.homePrimary.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppDimens.mapSheetHandleRadius,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'пошук штрафу',
                              style: TextStyle(
                                color: AppColors.homePrimary,
                                fontSize: 28,
                                height: 1.05,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            tooltip: 'Закрити',
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.homePrimary,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimens.spaceS),
                      TextField(
                        controller: _numberController,
                        enabled: !isBusy,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _lookup(),
                        style: const TextStyle(
                          color: AppColors.homeBodyText,
                          fontSize: 17,
                        ),
                        decoration: _inputDecoration(
                          hasText: _numberController.text.isNotEmpty,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spaceS),
                      Center(
                        child: _LookupSubmitButton(
                          isSearching: _isSearching,
                          isDisabled: isBusy,
                          onPressed: _lookup,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spaceM),
                      if (_isSearching)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: LoadingDots()),
                        )
                      else if (displayedFine != null) ...[
                        if (_controller.isVerifyingPayment) ...[
                          const FinePaymentVerifyingBanner(),
                          const SizedBox(height: 10),
                        ],
                        FineCardItem(
                          key: ValueKey(displayedFine.id),
                          fine: displayedFine,
                          showContextInfo: true,
                          isPaying:
                              _isPaying &&
                              (_controller.isSubmitting ||
                                  _controller.isVerifyingPayment),
                          isBusy: isBusy,
                          onPay: () => _handlePayFine(displayedFine),
                        ),
                      ] else if (_lookupError != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.fieldFill,
                            borderRadius: BorderRadius.circular(_cardRadius),
                          ),
                          child: Text(
                            _lookupError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.homePrimary,
                              fontSize: 17,
                              height: 1.3,
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Text(
                            'Введіть номер постанови, щоб знайти штраф за паркування, ПДР або проїзд у громадському транспорті',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.homeBodyText.withValues(
                                alpha: 0.72,
                              ),
                              fontSize: 15,
                              height: 1.3,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LookupSubmitButton extends StatelessWidget {
  final bool isSearching;
  final bool isDisabled;
  final VoidCallback onPressed;

  const _LookupSubmitButton({
    required this.isSearching,
    required this.isDisabled,
    required this.onPressed,
  });

  static const _width = 180.0;

  @override
  Widget build(BuildContext context) {
    if (isSearching || isDisabled) {
      return SizedBox(
        width: _width,
        height: AppDimens.buttonHeight,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.mapApplyDisabled,
            foregroundColor: AppColors.onPrimary,
            disabledForegroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.buttonRadius),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Neucha',
              fontSize: 20,
            ),
          ),
          child: isSearching
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.onPrimary,
                  ),
                )
              : const Text('знайти'),
        ),
      );
    }

    final searchTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 2,
          shadowColor: AppColors.homeShadow,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 20,
          ),
        ),
      ),
    );

    return SizedBox(
      width: _width,
      child: Theme(
        data: searchTheme,
        child: RedButton(
          text: 'знайти',
          onPressed: onPressed,
        ),
      ),
    );
  }
}
