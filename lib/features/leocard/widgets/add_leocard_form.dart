import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/red_button.dart';

/// Warm-orange inline card form for adding a new LeoCard number.
class AddLeocardForm extends StatelessWidget {
  final TextEditingController cardNumberController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const AddLeocardForm({
    super.key,
    required this.cardNumberController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  static const _containerRadius = 24.0;
  static const _fieldRadius = 22.0;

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.homeSun,
        borderRadius: BorderRadius.circular(_containerRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: cardNumberController,
            enabled: !isSubmitting,
            maxLength: 32,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d\s-]')),
            ],
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            onSubmitted: (_) {
              if (!isSubmitting) onSubmit();
            },
            style: const TextStyle(
              color: AppColors.homeBodyText,
              fontSize: 17,
            ),
            decoration: _pillDecoration('введіть номер картки'),
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 204,
              height: AppDimens.buttonHeight,
              child: isSubmitting
                  ? ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.mapApplyDisabled,
                        foregroundColor: AppColors.onPrimary,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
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
                        text: 'додати картку',
                        onPressed: onSubmit,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
