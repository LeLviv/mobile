import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/payment/money_date_formatter.dart';
import '../../core/payment/widgets/payment_ui_components.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_message.dart';
import 'controller/leocard_controller.dart';
import 'data/leocard_repository.dart';
import 'data/leocard_repository_factory.dart';
import 'models/leocard.dart';
import 'models/leocard_topup_result.dart';

class LeocardTopupPage extends StatefulWidget {
  final Leocard card;
  final LeocardController? controller;
  final LeocardRepository? repository;

  const LeocardTopupPage({
    super.key,
    required this.card,
    this.controller,
    this.repository,
  });

  @override
  State<LeocardTopupPage> createState() => _LeocardTopupPageState();
}

class _LeocardTopupPageState extends State<LeocardTopupPage> {
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _invalidAmountMessage =
      'Сума поповнення має бути від 1 до 10 000 грн';

  late final LeocardController _controller;
  late final bool _ownsController;
  final _amountController = TextEditingController();

  late Leocard _latestCard;
  bool _didChange = false;

  @override
  void initState() {
    super.initState();
    _latestCard = widget.card;
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = LeocardController(
        widget.repository ?? createLeocardRepository(),
      );
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Leocard _resolveCurrentCard() {
    for (final c in _controller.cards) {
      if (c.id == widget.card.id) {
        return c;
      }
    }
    return _latestCard;
  }

  void _syncLatestCard() {
    for (final c in _controller.cards) {
      if (c.id == widget.card.id) {
        if (c.balanceKopiyok != _latestCard.balanceKopiyok) {
          _didChange = true;
        }
        _latestCard = c;
        return;
      }
    }
  }

  void _handleBack() {
    if (!mounted) return;
    Navigator.of(context).pop(_didChange);
  }

  int? _parseAmountKopiyok(String rawText) {
    final normalized = rawText.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;

    if (!RegExp(r'^\d+([.]\d{1,2})?$').hasMatch(normalized)) {
      return null;
    }

    final uah = double.tryParse(normalized);
    if (uah == null || !uah.isFinite) return null;

    final kopiyok = (uah * 100).round();
    if (kopiyok < LeocardController.minTopupKopiyok ||
        kopiyok > LeocardController.maxTopupKopiyok) {
      return null;
    }
    return kopiyok;
  }

  void _showError(String message) {
    if (!mounted) return;
    showAppMessage(context, message, variant: AppMessageVariant.errorThreePaws);
  }

  Future<void> _confirmAndDelete() async {
    if (_controller.isSubmitting || _controller.isVerifyingPayment) return;

    final currentCard = _resolveCurrentCard();
    final confirmed = await showPaymentConfirmDialog(
      context,
      title: 'Видалити картку ЛеоКарт?',
      content: 'Номер: ${currentCard.cardNumber}',
    );

    if (!confirmed || !mounted) return;

    final deleted = await _controller.deleteCard(currentCard.id);
    if (!mounted) return;

    if (deleted) {
      _didChange = true;
      Navigator.of(context).pop(true);
    } else {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showError(message);
    }
  }

  Future<void> _refreshAfterCancelledTopup(int previousBalanceKopiyok) async {
    await _controller.loadCards();
    if (!mounted) return;

    if (_controller.hasError) {
      _controller.clearError();
    }
    _syncLatestCard();
    if (_latestCard.balanceKopiyok != previousBalanceKopiyok) {
      _didChange = true;
      _amountController.clear();
      setState(() {});
    }
  }

  Future<void> _handleTopup() async {
    if (_controller.isSubmitting || _controller.isVerifyingPayment) return;

    final amountKopiyok = _parseAmountKopiyok(_amountController.text);
    if (amountKopiyok == null) {
      _showError(_invalidAmountMessage);
      return;
    }

    FocusScope.of(context).unfocus();

    final currentCard = _resolveCurrentCard();
    final previousBalanceKopiyok = currentCard.balanceKopiyok;

    await runPaymentCheckoutFlow<LeocardTopupResult, bool>(
      context: context,
      isMounted: () => mounted,
      initiatePayment: () =>
          _controller.initiateTopup(currentCard.id, amountKopiyok),
      checkoutUrlOf: (result) => result.checkoutUrl,
      checkoutTitle: 'Поповнення ЛеоКарт',
      verifyPayment: (_) => _controller.pollBalanceAfterTopup(
        currentCard.id,
        previousBalanceKopiyok,
      ),
      onPollCompleted: (_) => _syncLatestCard(),
      isPaymentConfirmed: (updated) =>
          updated || _latestCard.balanceKopiyok > previousBalanceKopiyok,
      hasError: () => _controller.hasError,
      getErrorMessage: () => _controller.errorMessage,
      clearError: _controller.clearError,
      confirmedMessage: 'Баланс успішно поповнено',
      processingMessage: 'Оплата ще обробляється. Баланс оновиться незабаром',
      onConfirmed: () {
        _didChange = true;
        _amountController.clear();
        setState(() {});
      },
      onProcessing: () => _didChange = true,
      onCancelled: () => _refreshAfterCancelledTopup(previousBalanceKopiyok),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.homeBackground,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final currentCard = _resolveCurrentCard();
              final isBusy =
                  _controller.isSubmitting || _controller.isVerifyingPayment;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.smallGap,
                      AppDimens.formFieldGap,
                      AppDimens.smallGap,
                      0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: _handleBack,
                          tooltip: 'Назад',
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.homePrimary,
                            size: 26,
                          ),
                        ),
                        IconButton(
                          onPressed: isBusy ? null : _confirmAndDelete,
                          tooltip: 'Видалити картку',
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: isBusy
                                ? AppColors.mapApplyDisabled
                                : AppColors.homePrimary.withValues(alpha: 0.8),
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.homeScreenPadding + 4,
                        AppDimens.spaceM,
                        AppDimens.homeScreenPadding + 4,
                        AppDimens.spaceL,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'мій леокарт',
                            style: AppTextStyles.mapSheetTitle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currentCard.cardNumber,
                            style: const TextStyle(
                              color: AppColors.homeBodyText,
                              fontSize: 21,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 44),
                          Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formatKopiyok(currentCard.balanceKopiyok),
                                style: const TextStyle(
                                  color: AppColors.homeBodyText,
                                  fontSize: 54,
                                  height: 1.05,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          if (_controller.isVerifyingPayment) ...[
                            const PaymentVerifyingBanner(
                              backgroundColor: AppColors.homeCard,
                            ),
                            const SizedBox(height: AppDimens.spaceM),
                          ] else
                            const SizedBox(height: 16),
                          WarmOrangeFormCard(
                            padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
                            submitText: 'поповнити',
                            submitWidth: 214,
                            submitSpacing: 18,
                            isSubmitting: isBusy,
                            onSubmit: _handleTopup,
                            children: [
                              PaymentPillTextField(
                                controller: _amountController,
                                enabled: !isBusy,
                                hintText: 'введіть суму поповнення (грн)',
                                fillColor: AppColors.homeCard,
                                maxLength: 10,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[\d.,]'),
                                  ),
                                ],
                                unfocusOnTapOutside: true,
                                onSubmitted: (_) {
                                  if (!isBusy) _handleTopup();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
