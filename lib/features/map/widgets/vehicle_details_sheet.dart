import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';

class VehicleDetailsSheet extends StatelessWidget {
  const VehicleDetailsSheet({super.key, required this.vehicle, this.route});

  final VehiclePosition vehicle;
  final RouteDto? route;

  String _fallbackRouteLabel() {
    final routeId = vehicle.trip?.routeId?.trim();
    return (routeId != null && routeId.isNotEmpty) ? routeId : '—';
  }

  String _formatHeaderRouteName() {
    return route?.displayName ?? _fallbackRouteLabel();
  }

  String _formatFullRoute() {
    final currentRoute = route;
    if (currentRoute == null) return _fallbackRouteLabel();

    final shortName = currentRoute.routeShortName?.trim() ?? '';
    final longName = currentRoute.routeLongName?.trim() ?? '';
    if (shortName.isNotEmpty && longName.isNotEmpty && longName != shortName) {
      return '$shortName — $longName';
    }
    return currentRoute.displayName;
  }

  String _formatSpeed() {
    final speedMps = vehicle.position?.speedMetersPerSecond;
    if (speedMps == null) return '—';
    final speedKmh = speedMps * 3.6;
    return '${speedKmh.toStringAsFixed(1)} ${AppStrings.mapSpeedUnitKmh}';
  }

  @override
  Widget build(BuildContext context) {
    final headerColor = route?.category.color ?? AppColors.blue;
    final bottomPadding =
        AppDimens.mapSheetPaddingBottom + MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimens.mapSheetPaddingH,
        AppDimens.mapSheetPaddingTop,
        AppDimens.mapSheetPaddingH,
        bottomPadding,
      ),
      decoration: const BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.mapSheetRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimens.mapSheetHandleWidth,
            height: AppDimens.mapSheetHandleHeight,
            decoration: BoxDecoration(
              color: AppColors.homePrimary,
              borderRadius: BorderRadius.circular(
                AppDimens.mapSheetHandleRadius,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.homeShadow,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.spaceM),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.mapDetailsPaddingH,
              vertical: AppDimens.mapDetailsPaddingV,
            ),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(
                AppDimens.mapDetailsCardRadius,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.homeShadow,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _VehicleHeader(
                  title: _formatHeaderRouteName(),
                  accentColor: headerColor,
                ),
                const Divider(
                  height: AppDimens.spaceL,
                  thickness: 1,
                  color: AppColors.mapDivider,
                ),
                _DetailRow(
                  icon: Icons.directions_bus_rounded,
                  iconColor: headerColor,
                  label: AppStrings.mapRoute,
                  value: _formatFullRoute(),
                ),
                const SizedBox(height: AppDimens.smallGap),
                _DetailRow(
                  icon: Icons.speed_rounded,
                  iconColor: headerColor,
                  label: AppStrings.mapSpeed,
                  value: _formatSpeed(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader({required this.title, required this.accentColor});

  final String title;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: AppDimens.mapDetailsAvatarSize,
          height: AppDimens.mapDetailsAvatarSize,
          decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
          child: const Icon(
            Icons.navigation_rounded,
            color: AppColors.homeOnPrimary,
            size: AppDimens.mapDetailsIconSize,
          ),
        ),
        const SizedBox(width: AppDimens.smallGap),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mapDetailsTitle,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: AppDimens.mapDetailsIconSize),
        const SizedBox(width: AppDimens.smallGap),
        Text('$label:', style: AppTextStyles.mapDetailsLabel),
        const SizedBox(width: AppDimens.formFieldGap),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mapDetailsValue,
          ),
        ),
      ],
    );
  }
}
