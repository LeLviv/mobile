import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_scale.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_dots.dart';

/// Shared responsive layout for login and registration screens with the lion
/// header at the top and a non-overlapping form below on [AppColors.background].
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.headerTopFactor,
    required this.formTopFactor,
    required this.maxFormTopHeightFactor,
    required this.child,
  });

  final double headerTopFactor;
  final double formTopFactor;
  final double maxFormTopHeightFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final s = AppScale(context);
    final w = media.size.width;
    final h = media.size.height;

    final effectiveW = w.clamp(320.0, AppDimens.authFormMaxWidth);
    final idealHeaderTop = effectiveW * headerTopFactor;
    final idealFormTop = effectiveW * formTopFactor + idealHeaderTop;
    final formTop = idealFormTop.clamp(
      h * AppDimens.authMinFormTopHeightFactor,
      h * maxFormTopHeightFactor,
    );
    final headerTop = formTop - effectiveW * formTopFactor;
    final bottomPadding = (h * AppDimens.authBottomPaddingFactor).clamp(
      AppDimens.authBottomPaddingMin,
      AppDimens.authBottomPaddingMax,
    );
    final langFontSize = s
        .font(AppDimens.authLangFontSizeScale)
        .clamp(AppDimens.authLangFontSizeMin, AppDimens.authLangFontSizeMax);

    return Scaffold(
      backgroundColor: AppColors.headerRed,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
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
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppDimens.authFormMaxWidth,
                            ),
                            child: Image.asset(
                              AppAssets.registerHeader,
                              width: w,
                              fit: BoxFit.fitWidth,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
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
                    child: Text(
                      AppStrings.languageCode,
                      style: AppTextStyles.authLanguageBadge.copyWith(
                        fontSize: langFontSize,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  formTop,
                  AppDimens.screenPadding,
                  media.padding.bottom + bottomPadding,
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

/// Shared Google authentication button for login and registration screens.
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    return FractionallySizedBox(
      widthFactor: 0.55,
      child: SizedBox(
        height: s.w(0.12),
        child: OutlinedButton(
          onPressed: onPressed,
          style:
              OutlinedButton.styleFrom(
                backgroundColor: AppColors.fieldFill,
                foregroundColor: AppColors.primary,
                shape: const StadiumBorder(),
              ).copyWith(
                side: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.focused)) {
                    return const BorderSide(color: AppColors.primary, width: 2);
                  }
                  return BorderSide.none;
                }),
              ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: TextStyle(fontSize: s.font(0.04))),
          ),
        ),
      ),
    );
  }
}
