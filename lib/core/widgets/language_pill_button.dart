import 'package:material_ui/material_ui.dart';

import '../localization/locale_controller.dart';
import '../theme/app_colors.dart';

class LanguagePillButton extends StatelessWidget {
  const LanguagePillButton({
    super.key,
    this.filled = true,
    this.width = 58,
    this.height = 30,
    this.fontSize = 15,
  });

  /// When `true` (User Settings), renders a red pill with white text.
  /// When `false` (Login/Register), renders a white pill with red text.
  final bool filled;
  final double width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final label = LocaleController.instance.language.label;
        final bgColor = filled ? AppColors.loginAccent : Colors.white;
        final fgColor = filled ? Colors.white : AppColors.loginAccent;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: LocaleController.instance.toggle,
            borderRadius: BorderRadius.circular(height / 2),
            child: Ink(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(height / 2),
                boxShadow: [
                  BoxShadow(
                    color: (filled ? AppColors.loginAccent : Colors.black)
                        .withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
