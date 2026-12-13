import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_scale.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';

class VehicleDetailsSheet extends StatelessWidget {
  const VehicleDetailsSheet({super.key, required this.vehicle, this.route});

  final VehiclePosition vehicle;
  final RouteDto? route;

  String _formatHeaderRouteName() {
    if (route != null) {
      return route!.displayName;
    }
    final routeId = vehicle.trip?.routeId?.trim();
    if (routeId != null && routeId.isNotEmpty) {
      return routeId;
    }
    return '—';
  }

  String _formatFullRoute() {
    if (route != null) {
      final shortName = route!.routeShortName?.trim();
      final longName = route!.routeLongName?.trim();
      if (shortName != null &&
          shortName.isNotEmpty &&
          longName != null &&
          longName.isNotEmpty &&
          longName != shortName) {
        return '$shortName — $longName';
      }
      return route!.displayName;
    }
    final routeId = vehicle.trip?.routeId?.trim();
    if (routeId != null && routeId.isNotEmpty) {
      return routeId;
    }
    return '—';
  }

  String _formatSpeed() {
    final speedMps = vehicle.position?.speedMetersPerSecond;
    if (speedMps == null) return '—';
    final speedKmh = speedMps * 3.6;
    return '${speedKmh.toStringAsFixed(1)} ${AppStrings.mapSpeedUnitKmh}';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    final headerColor = route?.category.color ?? AppColors.blue;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            s.w(0.03),
            AppDimens.screenPadding,
            s.w(0.05),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.loginAccent.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              SizedBox(height: s.w(0.04)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: s.w(0.045),
                  vertical: s.w(0.04),
                ),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: s.w(0.11),
                          height: s.w(0.11),
                          decoration: BoxDecoration(
                            color: headerColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.navigation_rounded,
                            color: Colors.white,
                            size: s.w(0.06),
                          ),
                        ),
                        SizedBox(width: s.w(0.035)),
                        Expanded(
                          child: Text(
                            _formatHeaderRouteName(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'LibreFranklin',
                              fontSize: s.font(0.06),
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      height: s.w(0.06),
                      thickness: 1,
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                    _DetailRow(
                      icon: Icons.directions_bus_rounded,
                      iconColor: headerColor,
                      label: AppStrings.mapRoute,
                      value: _formatFullRoute(),
                    ),
                    SizedBox(height: s.w(0.025)),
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
        ),
      ),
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
    final s = AppScale(context);
    return Row(
      children: [
        Icon(icon, color: iconColor, size: s.w(0.055)),
        SizedBox(width: s.w(0.03)),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: s.font(0.04),
            fontWeight: FontWeight.w700,
            color: AppColors.primary.withValues(alpha: 0.75),
          ),
        ),
        SizedBox(width: s.w(0.02)),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: s.font(0.042),
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
