import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/payment/widgets/payment_ui_components.dart';
import '../../../core/theme/app_colors.dart';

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

  @override
  Widget build(BuildContext context) {
    return WarmOrangeFormCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      submitText: 'додати картку',
      isSubmitting: isSubmitting,
      onSubmit: onSubmit,
      children: [
        PaymentPillTextField(
          controller: cardNumberController,
          enabled: !isSubmitting,
          hintText: 'введіть номер картки',
          fillColor: AppColors.homeCard,
          maxLength: 32,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d\s-]')),
          ],
          unfocusOnTapOutside: true,
          onSubmitted: (_) {
            if (!isSubmitting) onSubmit();
          },
        ),
      ],
    );
  }
}
