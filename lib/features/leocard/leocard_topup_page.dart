import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/payment/money_date_formatter.dart';
import '../../core/payment/payment_checkout_screen.dart';
import '../../core/payment/payment_flow_result.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_message.dart';
import '../../core/widgets/red_button.dart';
import 'controller/leocard_controller.dart';
import 'data/leocard_repository.dart';
import 'data/leocard_repository_factory.dart';
import 'models/leocard.dart';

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
  static const _containerRadius = 24.0;
  static const _fieldRadius = 22.0;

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
    showAppMessage(
      context,
      message,
      variant: AppMessageVariant.errorThreePaws,
    );
  }

  void _showProcessingSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Оплата ще обробляється. Баланс оновиться незабаром',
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

  Future<void> _confirmAndDelete() async {
    if (_controller.isSubmitting || _controller.isVerifyingPayment) return;

    final currentCard = _resolveCurrentCard();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.homeCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.eventsCardRadius),
        ),
        title: const Text(
          'Видалити картку ЛеоКарт?',
          style: TextStyle(
            color: AppColors.homePrimary,
            fontSize: 24,
          ),
        ),
        content: Text(
          'Номер: ${currentCard.cardNumber}',
          style: const TextStyle(
            color: AppColors.homeBodyText,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Скасувати',
              style: TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 18,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Видалити',
              style: TextStyle(
                color: AppColors.homePrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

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

    final result = await _controller.initiateTopup(
      currentCard.id,
      amountKopiyok,
    );
    if (!mounted) return;

    if (result == null) {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showError(message);
      return;
    }

    final flowResult = await Navigator.of(context).push<PaymentFlowResult>(
      MaterialPageRoute(
        builder: (_) => PaymentCheckoutScreen(
          checkoutUrl: result.checkoutUrl,
          title: 'Поповнення ЛеоКарт',
        ),
      ),
    );
    if (!mounted) return;

    if (flowResult == PaymentFlowResult.returned) {
      final updated = await _controller.pollBalanceAfterTopup(
        currentCard.id,
        previousBalanceKopiyok,
      );
      if (!mounted) return;

      _syncLatestCard();
      final balanceIncreased =
          updated || _latestCard.balanceKopiyok > previousBalanceKopiyok;

      if (balanceIncreased) {
        _didChange = true;
        _amountController.clear();
        setState(() {});
        showAppMessage(context, 'Баланс успішно поповнено');
      } else if (_controller.hasError) {
        final message = _controller.errorMessage ?? _fallbackError;
        _controller.clearError();
        _showError(message);
      } else {
        _didChange = true;
        _showProcessingSnackBar();
      }
    } else {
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
  }

  InputDecoration _pillDecoration(String hint) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      filled: true,
      fillColor: AppColors.homeCard,
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.hint,
        fontSize: 16,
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
    final buttonTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 4,
          shadowColor: AppColors.homeShadow,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 19,
          ),
        ),
      ),
    );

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
                            const _PaymentVerifyingBanner(),
                            const SizedBox(height: AppDimens.spaceM),
                          ] else
                            const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
                            decoration: BoxDecoration(
                              color: AppColors.homeSun,
                              borderRadius: BorderRadius.circular(
                                _containerRadius,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: _amountController,
                                  enabled: !isBusy,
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
                                  onTapOutside: (_) =>
                                      FocusScope.of(context).unfocus(),
                                  onSubmitted: (_) {
                                    if (!isBusy) _handleTopup();
                                  },
                                  style: const TextStyle(
                                    color: AppColors.homeBodyText,
                                    fontSize: 17,
                                  ),
                                  decoration: _pillDecoration(
                                    'введіть суму поповнення (грн)',
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Center(
                                  child: SizedBox(
                                    width: 214,
                                    height: AppDimens.buttonHeight,
                                    child: isBusy
                                        ? ElevatedButton(
                                            onPressed: null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              disabledBackgroundColor:
                                                  AppColors.mapApplyDisabled,
                                              foregroundColor:
                                                  AppColors.onPrimary,
                                              padding: EdgeInsets.zero,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppDimens.buttonRadius,
                                                    ),
                                              ),
                                            ),
                                            child: const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: AppColors.onPrimary,
                                              ),
                                            ),
                                          )
                                        : Theme(
                                            data: buttonTheme,
                                            child: RedButton(
                                              text: 'поповнити',
                                              onPressed: _handleTopup,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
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

class _PaymentVerifyingBanner extends StatelessWidget {
  const _PaymentVerifyingBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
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
