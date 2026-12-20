import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_routes.dart';
import 'package:mobile/core/constants/feature_flags.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/features/leocard/widgets/leocard_section.dart';
import 'package:mobile/features/map/controllers/transport_map_controller.dart';
import 'package:mobile/features/map/expanded_map_screen.dart';
import 'package:mobile/features/map/services/vehicle_service.dart';
import 'package:mobile/features/map/widgets/transport_map_view.dart';

typedef MapPage = TransportPage;

class TransportPage extends StatefulWidget {
  const TransportPage({super.key, this.vehicleService});

  final VehicleService? vehicleService;

  @override
  State<TransportPage> createState() => _TransportPageState();
}

class _TransportPageState extends State<TransportPage> {
  late final TransportMapController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TransportMapController(vehicleService: widget.vehicleService)
      ..init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openExpandedMap() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpandedMapScreen(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomNavClearance =
        AppDimens.navHeight +
        (AppDimens.navMargin * 2) +
        AppDimens.mapNavClearanceExtra;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.smallGap,
        AppDimens.screenPadding,
        bottomNavClearance,
      ),
      child: Column(
        children: [
          if (FeatureFlags.showLeoCard) ...[
            Flexible(
              flex: 11,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TransportMyCarsButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.myCars),
                    ),
                    const SizedBox(height: 14),
                    const LeocardSection(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Contracted live-updating map card
          Expanded(
            flex: 10,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimens.mapCardRadius),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.mapShadowLight,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.mapCardRadius),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: TransportMapView(
                        controller: _controller,
                        interactive: false,
                        attributionBottomPadding:
                            AppDimens.mapAttributionBottomPreview,
                      ),
                    ),
                    Positioned(
                      top: AppDimens.mapExpandButtonInset,
                      right: AppDimens.mapExpandButtonInset,
                      child: Material(
                        color: AppColors.fieldFill,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(
                          AppDimens.mapExpandButtonRadius,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppDimens.mapExpandButtonRadius,
                          ),
                          onTap: _openExpandedMap,
                          child: const SizedBox(
                            width: AppDimens.mapExpandButtonSize,
                            height: AppDimens.mapExpandButtonSize,
                            child: Icon(
                              Icons.crop_free_rounded,
                              color: AppColors.homePrimary,
                              size: AppDimens.mapExpandIconSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
