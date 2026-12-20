import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/red_button.dart';

class AddVehicleForm extends StatelessWidget {
  final TextEditingController labelController;
  final TextEditingController plateController;
  final bool isSubmitting;
  final VoidCallback onPhotoTap;
  final VoidCallback onSubmit;

  const AddVehicleForm({
    super.key,
    required this.labelController,
    required this.plateController,
    required this.isSubmitting,
    required this.onPhotoTap,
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
      fillColor: AppColors.fieldFill,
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
    final baseTheme = Theme.of(context);
    final buttonTheme = baseTheme.copyWith(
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
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.homeSun,
        borderRadius: BorderRadius.circular(_containerRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: labelController,
            enabled: !isSubmitting,
            maxLength: 64,
            textInputAction: TextInputAction.next,
            style: const TextStyle(
              color: AppColors.homeBodyText,
              fontSize: 17,
            ),
            decoration: _pillDecoration('введіть назву (напр. моя Ластівка)'),
          ),
          const SizedBox(height: AppDimens.spaceS),
          TextField(
            controller: plateController,
            enabled: !isSubmitting,
            maxLength: 32,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!isSubmitting) onSubmit();
            },
            style: const TextStyle(
              color: AppColors.homeBodyText,
              fontSize: 17,
            ),
            decoration: _pillDecoration(
              'введіть номерний знак (напр. ВС 4560 АХ)',
            ),
          ),
          const SizedBox(height: AppDimens.spaceS),
          Material(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(_fieldRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isSubmitting ? null : onPhotoTap,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'завантажте файл із фото',
                        style: TextStyle(
                          color: AppColors.homeBodyText,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.add,
                      color: AppColors.homeBodyText,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.spaceM),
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
                        text: 'додати авто',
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
