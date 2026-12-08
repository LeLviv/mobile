import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_scale.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';

class VehicleDetailsSheet extends StatelessWidget {
  const VehicleDetailsSheet({
    super.key,
    required this.vehicle,
  });

  final VehiclePosition vehicle;

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    final rawLabel = vehicle.vehicle?.label?.trim();
    final label = (rawLabel != null && rawLabel.isNotEmpty)
        ? rawLabel
        : '—';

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
            s.w(0.06),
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
              SizedBox(height: s.w(0.045)),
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
                child: Row(
                  children: [
                    Container(
                      width: s.w(0.12),
                      height: s.w(0.12),
                      decoration: const BoxDecoration(
                        color: AppColors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.navigation_rounded,
                        color: AppColors.text,
                        size: s.w(0.065),
                      ),
                    ),
                    SizedBox(width: s.w(0.04)),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'LibreFranklin',
                          fontSize: s.font(0.065),
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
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