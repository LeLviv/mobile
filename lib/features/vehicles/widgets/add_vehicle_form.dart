import 'package:material_ui/material_ui.dart';

import '../../../core/payment/widgets/payment_ui_components.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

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

  static const _fieldRadius = 22.0;

  @override
  Widget build(BuildContext context) {
    return WarmOrangeFormCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      submitText: 'додати авто',
      submitSpacing: AppDimens.spaceM,
      isSubmitting: isSubmitting,
      onSubmit: onSubmit,
      children: [
        PaymentPillTextField(
          controller: labelController,
          enabled: !isSubmitting,
          maxLength: 64,
          textInputAction: TextInputAction.next,
          hintText: 'введіть назву (напр. моя Ластівка)',
        ),
        const SizedBox(height: AppDimens.spaceS),
        PaymentPillTextField(
          controller: plateController,
          enabled: !isSubmitting,
          maxLength: 32,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (!isSubmitting) onSubmit();
          },
          hintText: 'введіть номерний знак (напр. ВС 4560 АХ)',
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
                  Icon(Icons.add, color: AppColors.homeBodyText, size: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
