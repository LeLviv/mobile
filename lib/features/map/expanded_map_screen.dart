import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/map/controllers/transport_map_controller.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/widgets/route_filter_sheet.dart';
import 'package:mobile/features/map/widgets/station_route_filter_bar.dart';
import 'package:mobile/features/map/widgets/transport_map_view.dart';

class ExpandedMapScreen extends StatelessWidget {
  const ExpandedMapScreen({super.key, required this.controller});

  /// Toggle to false (or delete StationRouteFilterBar) to disable/remove
  /// the top station-to-station route filter UI.
  static const bool enableStationFilter = true;

  final TransportMapController controller;

  void _openCategorySheet(BuildContext context, TransportCategory category) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => RouteFilterSheet(
        category: category,
        routes: controller.routeGroupsForCategory(category),
        selectedGroupKeys: controller.selectedGroupKeys,
        onApply: (keys) => controller.updateCategorySelection(category, keys),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: TransportMapView(
              controller: controller,
              interactive: true,
              attributionBottomPadding: 118,
            ),
          ),
          // Top bar: Back button + optional Station-to-Station filter
          Positioned(
            top: 10,
            left: 10,
            right: 12,
            child: SafeArea(
              bottom: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFFD95338),
                        size: 28,
                      ),
                    ),
                  ),
                  if (enableStationFilter) ...[
                    const SizedBox(width: 4),
                    Expanded(
                      child: StationRouteFilterBar(controller: controller),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Bottom transport type & stop bar
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: SafeArea(
              top: false,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final stopsEnabled = controller.showStops;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3EE),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        for (final category in TransportCategory.values)
                          Expanded(
                            child: _BottomPinItem(
                              label: category.labelUk,
                              color: category.color,
                              isActive: controller.hasSelectedRoutesForCategory(
                                category,
                              ),
                              isStopPin: false,
                              onTap: () =>
                                  _openCategorySheet(context, category),
                            ),
                          ),
                        Expanded(
                          child: _BottomPinItem(
                            label: AppStrings.mapStops,
                            color: stopsEnabled
                                ? const Color(0xFFF4362C)
                                : const Color(0xFF9E9E9E),
                            isActive: stopsEnabled,
                            isStopPin: true,
                            onTap: controller.toggleStops,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomPinItem extends StatelessWidget {
  const _BottomPinItem({
    required this.label,
    required this.color,
    required this.isActive,
    required this.isStopPin,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isActive;
  final bool isStopPin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pinOpacity = isStopPin ? 1.0 : (isActive ? 1.0 : 0.72);
    final labelColor = (isStopPin && !isActive)
        ? const Color(0xFF757575)
        : Colors.black87;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          Opacity(
            opacity: pinOpacity,
            child: CustomPaint(
              size: const Size(46, 52),
              painter: _BottomTeardropPinPainter(
                color: color,
                hasInnerWhiteCircle: isStopPin,
                showActiveRing: isActive && !isStopPin,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomTeardropPinPainter extends CustomPainter {
  const _BottomTeardropPinPainter({
    required this.color,
    required this.hasInnerWhiteCircle,
    required this.showActiveRing,
  });

  final Color color;
  final bool hasInnerWhiteCircle;
  final bool showActiveRing;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final radius = w * 0.45;
    final center = Offset(w / 2, radius + 2);

    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.55, center.dy + radius * 0.78)
      ..lineTo(w / 2, h - 1)
      ..lineTo(center.dx + radius * 0.55, center.dy + radius * 0.78)
      ..close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(pinPath, fillPaint);

    if (hasInnerWhiteCircle) {
      final whitePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, radius * 0.54, whitePaint);
    } else if (showActiveRing) {
      final ringPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(center, radius * 0.65, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BottomTeardropPinPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.hasInnerWhiteCircle != hasInnerWhiteCircle ||
        oldDelegate.showActiveRing != showActiveRing;
  }
}
