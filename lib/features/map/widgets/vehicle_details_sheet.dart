import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_scale.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';
import 'package:mobile/features/map/widgets/map_bottom_sheet_container.dart';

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
    final s = AppScale(context);
    final headerColor = route?.category.color ?? AppColors.blue;

    return MapBottomSheetContainer(
      bottomPadding: s.w(0.05),
      children: [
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
              _VehicleHeader(
                title: _formatHeaderRouteName(),
                accentColor: headerColor,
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
    );
  }
}

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader({required this.title, required this.accentColor});

  final String title;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    return Row(
      children: [
        Container(
          width: s.w(0.11),
          height: s.w(0.11),
          decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
          child: Icon(
            Icons.navigation_rounded,
            color: Colors.white,
            size: s.w(0.06),
          ),
        ),
        SizedBox(width: s.w(0.035)),
        Expanded(
          child: Text(
            title,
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
