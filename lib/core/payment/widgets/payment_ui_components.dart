import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../widgets/app_message.dart';
import '../../widgets/loading_dots.dart';
import '../../widgets/red_button.dart';
import '../payment_checkout_screen.dart';
import '../payment_flow_result.dart';

/// Builds a Neucha [ThemeData] override for [RedButton] instances.
ThemeData buildPaymentButtonTheme(
  BuildContext context, {
  double fontSize = 19,
  double elevation = 4,
  Color? shadowColor = AppColors.homeShadow,
  double horizontalPadding = 24,
}) {
  return Theme.of(context).copyWith(
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: elevation,
        shadowColor: shadowColor,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 0,
        ),
        textStyle: TextStyle(fontFamily: 'Neucha', fontSize: fontSize),
      ),
    ),
  );
}

/// Builds a rounded pill [InputDecoration] shared across vehicles, LeoCard,
/// fines, and parking forms.
InputDecoration buildPaymentPillInputDecoration({
  required String hintText,
  Color fillColor = AppColors.fieldFill,
  double borderRadius = 22.0,
  double hintFontSize = 16.0,
  EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 15,
  ),
  double focusedBorderWidth = 1.8,
  bool hideCounter = true,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    filled: true,
    fillColor: fillColor,
    hintText: hintText,
    hintStyle: TextStyle(color: AppColors.hint, fontSize: hintFontSize),
    counterText: hideCounter ? '' : null,
    contentPadding: contentPadding,
    suffixIcon: suffixIcon,
    border: border(Colors.transparent, 0),
    enabledBorder: border(Colors.transparent, 0),
    disabledBorder: border(Colors.transparent, 0),
    focusedBorder: border(AppColors.homePrimary, focusedBorderWidth),
  );
}

/// White/cream rounded pill [TextField] used across payment & vehicle forms.
class PaymentPillTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final String hintText;
  final Color fillColor;
  final double borderRadius;
  final double hintFontSize;
  final EdgeInsetsGeometry contentPadding;
  final double focusedBorderWidth;
  final bool hideCounter;
  final Widget? suffixIcon;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool unfocusOnTapOutside;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const PaymentPillTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.enabled = true,
    this.fillColor = AppColors.fieldFill,
    this.borderRadius = 22.0,
    this.hintFontSize = 16.0,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 15,
    ),
    this.focusedBorderWidth = 1.8,
    this.hideCounter = true,
    this.suffixIcon,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.unfocusOnTapOutside = false,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      onTapOutside: unfocusOnTapOutside
          ? (_) => FocusScope.of(context).unfocus()
          : null,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: const TextStyle(color: AppColors.homeBodyText, fontSize: 17),
      decoration: buildPaymentPillInputDecoration(
        hintText: hintText,
        fillColor: fillColor,
        borderRadius: borderRadius,
        hintFontSize: hintFontSize,
        contentPadding: contentPadding,
        focusedBorderWidth: focusedBorderWidth,
        hideCounter: hideCounter,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// Primary red pill action button with loading spinner and disabled states.
class PaymentActionButton extends StatelessWidget {
  final String text;
  final double? width;
  final double? height;
  final bool isLoading;
  final bool isDisabled;
  final VoidCallback? onPressed;
  final double fontSize;
  final double elevation;
  final Color? shadowColor;
  final double horizontalPadding;
  final double disabledHorizontalPadding;
  final double spinnerSize;

  const PaymentActionButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height,
    this.isLoading = false,
    this.isDisabled = false,
    this.fontSize = 19,
    this.elevation = 4,
    this.shadowColor = AppColors.homeShadow,
    this.horizontalPadding = 24,
    this.disabledHorizontalPadding = 0,
    this.spinnerSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading || isDisabled || onPressed == null) {
      return SizedBox(
        width: width,
        height: height ?? AppDimens.buttonHeight,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.mapApplyDisabled,
            foregroundColor: AppColors.onPrimary,
            disabledForegroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: disabledHorizontalPadding == 0
                ? EdgeInsets.zero
                : EdgeInsets.symmetric(horizontal: disabledHorizontalPadding),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.buttonRadius),
            ),
            textStyle: TextStyle(fontFamily: 'Neucha', fontSize: fontSize),
          ),
          child: isLoading
              ? SizedBox(
                  width: spinnerSize,
                  height: spinnerSize,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.onPrimary,
                  ),
                )
              : Text(text),
        ),
      );
    }

    final buttonTheme = buildPaymentButtonTheme(
      context,
      fontSize: fontSize,
      elevation: elevation,
      shadowColor: shadowColor,
      horizontalPadding: horizontalPadding,
    );

    return SizedBox(
      width: width,
      height: height,
      child: Theme(
        data: buttonTheme,
        child: RedButton(text: text, onPressed: onPressed!),
      ),
    );
  }
}

/// Warm-orange (`AppColors.homeSun`) form container card with a centered
/// red submit button.
class WarmOrangeFormCard extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final List<Widget> children;
  final String submitText;
  final double submitWidth;
  final double submitSpacing;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const WarmOrangeFormCard({
    super.key,
    required this.children,
    required this.submitText,
    required this.isSubmitting,
    required this.onSubmit,
    this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 16),
    this.borderRadius = 24.0,
    this.submitWidth = 204.0,
    this.submitSpacing = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.homeSun,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...children,
          SizedBox(height: submitSpacing),
          Center(
            child: PaymentActionButton(
              text: submitText,
              width: submitWidth,
              isLoading: isSubmitting,
              onPressed: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact inline indicator displayed while polling backend payment status.
class PaymentVerifyingBanner extends StatelessWidget {
  final Color backgroundColor;

  const PaymentVerifyingBanner({
    super.key,
    this.backgroundColor = AppColors.fieldFill,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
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

/// Centered [LoadingDots] state widget with configurable padding.
class PaymentLoadingState extends StatelessWidget {
  final EdgeInsetsGeometry padding;

  const PaymentLoadingState({
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 24),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: const Center(child: LoadingDots()),
    );
  }
}

/// Shared error card with Ukrainian message and `"Спробувати ще раз"` button.
class PaymentErrorRetryCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final Color backgroundColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double messageFontSize;
  final double messageHeight;
  final double spacing;
  final double? buttonWidth;
  final bool compactButton;
  final double buttonFontSize;
  final double buttonElevation;
  final Color? buttonShadowColor;
  final double buttonHorizontalPadding;

  const PaymentErrorRetryCard({
    super.key,
    required this.message,
    required this.onRetry,
    this.backgroundColor = AppColors.fieldFill,
    this.borderRadius = 22.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    this.messageFontSize = 17.0,
    this.messageHeight = 1.3,
    this.spacing = AppDimens.spaceS,
    this.buttonWidth = 210.0,
    this.compactButton = true,
    this.buttonFontSize = 18.0,
    this.buttonElevation = 0.0,
    this.buttonShadowColor,
    this.buttonHorizontalPadding = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    final retryTheme = buildPaymentButtonTheme(
      context,
      fontSize: buttonFontSize,
      elevation: buttonElevation,
      shadowColor: buttonShadowColor,
      horizontalPadding: buttonHorizontalPadding,
    );

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.homePrimary,
              fontSize: messageFontSize,
              height: messageHeight,
            ),
          ),
          SizedBox(height: spacing),
          SizedBox(
            width: buttonWidth,
            height: compactButton
                ? AppDimens.buttonHeightCompact
                : AppDimens.buttonHeight,
            child: Theme(
              data: retryTheme,
              child: RedButton(
                text: 'Спробувати ще раз',
                compact: compactButton,
                onPressed: onRetry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a floating primary-colored [SnackBar] with consistent payment styling.
void showPaymentSnackBar(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 3),
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: AppColors.homeOnPrimary, fontSize: 16),
        ),
        backgroundColor: AppColors.homePrimary,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
}

/// Shows a styled confirmation dialog (used for deleting a vehicle or LeoCard).
Future<bool> showPaymentConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
  String cancelText = 'Скасувати',
  String confirmText = 'Видалити',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.homeCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.eventsCardRadius),
      ),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.homePrimary, fontSize: 24),
      ),
      content: Text(
        content,
        style: const TextStyle(color: AppColors.homeBodyText, fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            cancelText,
            style: const TextStyle(color: AppColors.homeBodyText, fontSize: 18),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            confirmText,
            style: const TextStyle(
              color: AppColors.homePrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Launches [PaymentCheckoutScreen], runs polling verification when the user
/// returns from Monobank checkout, and displays consistent Ukrainian feedback.
Future<void> runPaymentCheckoutFlow<TInit, TPoll>({
  required BuildContext context,
  required bool Function() isMounted,
  required Future<TInit?> Function() initiatePayment,
  required String Function(TInit result) checkoutUrlOf,
  required String checkoutTitle,
  required Future<TPoll> Function(TInit initiated) verifyPayment,
  required bool Function(TPoll pollResult) isPaymentConfirmed,
  required bool Function() hasError,
  required String? Function() getErrorMessage,
  required VoidCallback clearError,
  required String confirmedMessage,
  String processingMessage =
      'Оплата ще обробляється. Статус оновиться незабаром',
  String fallbackErrorMessage = "Помилка з'єднання. Спробуйте ще раз",
  void Function(TPoll pollResult)? onPollCompleted,
  VoidCallback? onConfirmed,
  VoidCallback? onProcessing,
  required Future<void> Function() onCancelled,
}) async {
  final initiated = await initiatePayment();
  if (!isMounted() || !context.mounted) return;

  if (initiated == null) {
    final message = getErrorMessage() ?? fallbackErrorMessage;
    clearError();
    showAppMessage(context, message, variant: AppMessageVariant.errorThreePaws);
    return;
  }

  final flowResult = await Navigator.of(context).push<PaymentFlowResult>(
    MaterialPageRoute(
      builder: (_) => PaymentCheckoutScreen(
        checkoutUrl: checkoutUrlOf(initiated),
        title: checkoutTitle,
      ),
    ),
  );
  if (!isMounted() || !context.mounted) return;

  if (flowResult == PaymentFlowResult.returned) {
    final pollResult = await verifyPayment(initiated);
    if (!isMounted() || !context.mounted) return;

    onPollCompleted?.call(pollResult);

    if (isPaymentConfirmed(pollResult)) {
      onConfirmed?.call();
      showAppMessage(context, confirmedMessage);
    } else if (hasError()) {
      final message = getErrorMessage() ?? fallbackErrorMessage;
      clearError();
      showAppMessage(
        context,
        message,
        variant: AppMessageVariant.errorThreePaws,
      );
    } else {
      onProcessing?.call();
      showPaymentSnackBar(context, processingMessage);
    }
  } else {
    await onCancelled();
  }
}
