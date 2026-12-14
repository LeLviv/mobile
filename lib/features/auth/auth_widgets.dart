import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_scale.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_dots.dart';

/// Shared layout for login and registration screens with the lion header
/// at the top and a non-overlapping form below on [AppColors.background].
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.headerTop,
    required this.formTop,
    required this.child,
  });

  final double headerTop;
  final double formTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final w = media.size.width;
    final h = media.size.height;

    return Scaffold(
      backgroundColor: AppColors.headerRed,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: h),
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: AppColors.background,
                  child: Stack(
                    children: [
                      Positioned(
                        top: headerTop,
                        left: 0,
                        right: 0,
                        child: Image.asset(
                          AppAssets.registerHeader,
                          width: w,
                          fit: BoxFit.fitWidth,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: media.padding.top + AppDimens.authLangTopOffset,
                right: AppDimens.authLangRightOffset,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.authLangPaddingH,
                      vertical: AppDimens.authLangPaddingV,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.fieldFill,
                      borderRadius: BorderRadius.circular(AppDimens.langRadius),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: AppDimens.authLangShadowBlur,
                          offset: Offset(0, AppDimens.authLangShadowOffsetY),
                        ),
                      ],
                    ),
                    child: const Text(
                      AppStrings.languageCode,
                      style: AppTextStyles.authLanguageBadge,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  formTop,
                  AppDimens.screenPadding,
                  media.padding.bottom + AppDimens.authBottomPadding,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimens.authFormMaxWidth,
                    ),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared primary blue action button for login and registration screens.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.height,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final double height;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          disabledBackgroundColor: AppColors.blueDark,
          foregroundColor: AppColors.text,
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: s.w(AppDimens.authButtonPaddingScale),
          ),
        ),
        child: isLoading
            ? const LoadingDots()
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: s.font(AppDimens.authButtonTextScale),
                    color: AppColors.text,
                  ),
                ),
              ),
      ),
    );
  }
}
