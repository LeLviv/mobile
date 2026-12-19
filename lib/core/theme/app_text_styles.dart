import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

abstract final class AppTextStyles {
  static const _font = 'Neucha';
  static const homeGreeting = TextStyle(
    fontSize: 14,
    height: 1.1,
    color: AppColors.homePrimary,
  );

  static const homeUserName = TextStyle(
    fontSize: 20,
    height: 1.1,
    color: AppColors.homePrimary,
  );

  static const homeTemperature = TextStyle(
    fontSize: 96,
    height: 1,
    color: AppColors.homeOnPrimary,
    shadows: [
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(0.1, 0)),
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(-0.1, 0)),
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(0, 0.1)),
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(0, -0.1)),
    ],
  );

  static const homeDegree = TextStyle(
    fontSize: 50,
    height: 1,
    color: AppColors.homeOnPrimary,
    shadows: [
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(0.6, 0)),
      Shadow(color: AppColors.homeOnPrimary, offset: Offset(-0.6, 0)),
    ],
  );

  static const homeWeatherTitle = TextStyle(
    fontSize: 34,
    height: 1.1,
    color: AppColors.homePrimary,
    shadows: [
      Shadow(color: AppColors.homePrimary, offset: Offset(0.2, 0)),
      Shadow(color: AppColors.homePrimary, offset: Offset(-0.2, 0)),
    ],
  );

  static const homeWeatherAdvice = TextStyle(
    fontSize: 17,
    height: 1.1,
    color: AppColors.homeBodyText,
  );

  static const homeButton = TextStyle(
    fontSize: 15,
    color: AppColors.homeOnPrimary,
  );

  static const homeNavLabel = TextStyle(fontFamily: _font, fontSize: 10);

  static const homeAlertTitle = TextStyle(height: 1);
  static const homeAlertBody = TextStyle(height: 1.2);

  static const authLanguageBadge = TextStyle(
    fontFamily: 'LibreFranklin',
    color: AppColors.primary,
    fontSize: AppDimens.authLangFontSizeMax,
    fontWeight: FontWeight.w900,
  );

  static const mapSheetTitle = TextStyle(
    fontFamily: _font,
    fontSize: 36,
    height: 1.05,
    color: AppColors.homePrimary,
  );

  static const mapSheetAction = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    height: 1.1,
    color: AppColors.homePrimary,
  );

  static const mapSearchInput = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    color: AppColors.homeBodyText,
  );

  static const mapSearchHint = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    color: AppColors.hint,
  );

  static const mapRouteCode = TextStyle(
    fontFamily: _font,
    fontSize: 26,
    height: 1.05,
    color: AppColors.homePrimary,
  );

  static const mapRouteName = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    height: 1.15,
    color: AppColors.homeBodyText,
  );

  static const mapApplyButton = TextStyle(
    fontFamily: _font,
    fontSize: 26,
    height: 1.0,
    color: AppColors.homeOnPrimary,
  );

  static const mapEmptyState = TextStyle(
    fontFamily: _font,
    fontSize: 17,
    color: AppColors.homePrimary,
  );

  static const mapBottomBarLabel = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.homeBodyText,
  );

  static const mapBottomBarLabelActive = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.homeBodyText,
  );

  static const mapBottomBarLabelInactive = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.mapStopLabelInactive,
  );

  static const mapMarkerBadge = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.homeCard,
    height: 1.0,
  );

  static const mapBottomBadge = TextStyle(
    fontFamily: _font,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.homeCard,
    height: 1.0,
  );

  static const mapFilterInput = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    color: AppColors.homeBodyText,
  );

  static const mapFilterHint = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    color: AppColors.hint,
  );

  static const mapFilterSuggestion = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    color: AppColors.homePrimary,
  );

  static const mapStopTooltip = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.homeBodyText,
  );

  static const mapAttribution = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    color: AppColors.homeBodyText,
  );

  static const mapDetailsTitle = TextStyle(
    fontFamily: _font,
    fontSize: 28,
    height: 1.1,
    color: AppColors.homePrimary,
  );

  static const mapDetailsLabel = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    color: AppColors.hint,
  );

  static const mapDetailsValue = TextStyle(
    fontFamily: _font,
    fontSize: 17,
    color: AppColors.homeBodyText,
  );
}
