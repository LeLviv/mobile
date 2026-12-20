import 'package:material_ui/material_ui.dart';

import '../../../core/payment/widgets/payment_ui_components.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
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

  const FineLookupSheet({super.key, this.repository});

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
    _controller = FinesController(widget.repository ?? createFinesRepository());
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

  Future<void> _refreshLookedUpFine(String fineNumber) async {
    final refreshed = await _controller.lookupByNumber(fineNumber);
    if (!mounted) return;
    if (refreshed != null) {
      setState(() => _lastFoundFine = refreshed);
    } else if (_controller.hasError) {
      _controller.clearError();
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
      await executeFinePaymentFlow(
        context: context,
        controller: _controller,
        fine: fine,
        isMounted: () => mounted,
        onPollCompleted: (updated) {
          if (updated != null) {
            setState(() => _lastFoundFine = updated);
          }
        },
        onCancelled: () => _refreshLookedUpFine(fine.fineNumber),
      );
    } finally {
      if (mounted) {
        setState(() => _isPaying = false);
      }
    }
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
                final hasText = _numberController.text.isNotEmpty;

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
                      PaymentPillTextField(
                        controller: _numberController,
                        enabled: !isBusy,
                        hintText: 'введіть номер постанови/штрафу',
                        borderRadius: AppDimens.fieldRadiusPill,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        focusedBorderWidth: 1.6,
                        hideCounter: false,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _lookup(),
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
                      ),
                      const SizedBox(height: AppDimens.spaceS),
                      Center(
                        child: PaymentActionButton(
                          text: 'знайти',
                          width: 180,
                          isLoading: _isSearching,
                          isDisabled: isBusy,
                          fontSize: 20,
                          elevation: 2,
                          horizontalPadding: 24,
                          disabledHorizontalPadding: 20,
                          spinnerSize: 18,
                          onPressed: _lookup,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spaceM),
                      if (_isSearching)
                        const PaymentLoadingState(
                          padding: EdgeInsets.symmetric(vertical: 20),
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
