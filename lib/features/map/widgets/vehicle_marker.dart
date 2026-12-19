import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_assets.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/features/map/models/route_dto.dart';

class VehicleMarker extends StatelessWidget {
  const VehicleMarker({
    super.key,
    required this.category,
    required this.bearingDegrees,
    required this.onTap,
    this.routeLabel,
  });

  final TransportCategory category;
  final double? bearingDegrees;
  final VoidCallback onTap;
  final String? routeLabel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: TransportMarkerBadge(
          category: category,
          bearingDegrees: bearingDegrees,
          label: routeLabel,
          width: AppDimens.mapVehicleBadgeWidth,
          height: AppDimens.mapVehicleBadgeHeight,
          textStyle: AppTextStyles.mapMarkerBadge,
        ),
      ),
    );
  }
}

class TransportMarkerBadge extends StatelessWidget {
  const TransportMarkerBadge({
    super.key,
    required this.category,
    this.bearingDegrees = 180,
    this.label,
    this.width = AppDimens.mapBottomBadgeWidth,
    this.height = AppDimens.mapBottomBadgeHeight,
    this.textStyle = AppTextStyles.mapBottomBadge,
  });

  final TransportCategory category;
  final double? bearingDegrees;
  final String? label;
  final double width;
  final double height;
  final TextStyle textStyle;

  // Center of the circle inside the 47x54 viewBox (cx: 23.2692, cy: 22.7363)
  static const Alignment _circleCenterAlignment = Alignment(-0.01, -0.158);

  String get _assetPath => switch (category) {
    TransportCategory.tram => AppAssets.markerTram,
    TransportCategory.bus => AppAssets.markerBus,
    TransportCategory.trolleybus => AppAssets.markerTrolleybus,
  };

  @override
  Widget build(BuildContext context) {
    final effectiveBearing = bearingDegrees ?? 180.0;
    final angleRadians = (effectiveBearing - 180.0) * (math.pi / 180.0);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.rotate(
              angle: angleRadians,
              alignment: _circleCenterAlignment,
              child: SvgPicture.asset(
                _assetPath,
                width: width,
                height: height,
                fit: BoxFit.contain,
              ),
            ),
          ),
          if (label != null && label!.isNotEmpty)
            Align(
              alignment: _circleCenterAlignment,
              child: SizedBox(
                width: width * 0.82,
                child: Text(
                  label!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
