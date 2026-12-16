import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_assets.dart';
import 'package:mobile/core/constants/app_location.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/map/controllers/transport_map_controller.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/route_geometry_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';
import 'package:mobile/features/map/widgets/vehicle_details_sheet.dart';
import 'package:mobile/features/map/widgets/vehicle_marker.dart';

class TransportMapView extends StatefulWidget {
  const TransportMapView({
    super.key,
    required this.controller,
    this.interactive = true,
    this.attributionBottomPadding = 8,
  });

  final TransportMapController controller;
  final bool interactive;
  final double attributionBottomPadding;

  @override
  State<TransportMapView> createState() => _TransportMapViewState();
}

class _TransportMapViewState extends State<TransportMapView> {
  String? _activeStopKey;

  bool get _hasTwoStationFilter =>
      widget.controller.fromStop != null && widget.controller.toStop != null;

  void _showVehiclePopup(VehiclePosition vehicle) {
    final routeId = vehicle.trip?.routeId;
    final route = routeId != null
        ? widget.controller.routesById[routeId]
        : null;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => VehicleDetailsSheet(vehicle: vehicle, route: route),
    );
  }

  void _showOsmCopyrightDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Map Data Attribution'),
        content: const SelectableText(
          'Map data © OpenStreetMap contributors, available under the Open '
          'Database License (ODbL).\n\nhttps://www.openstreetmap.org/copyright',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  List<Polyline> _buildRoutePolylines() {
    final lines = <Polyline>[];
    for (final entry in widget.controller.selectedGroupGeometries) {
      final color = entry.key.category.color;
      final seenShapes = <String>{};

      for (final variant in entry.value.variants) {
        final points = variant.latLngPoints;
        if (points.length < 2) continue;

        final shapeKey =
            (variant.shapeId != null && variant.shapeId!.isNotEmpty)
            ? variant.shapeId!
            : '${points.first.latitude}_${points.first.longitude}_${points.last.latitude}_${points.last.longitude}_${points.length}';
        if (!seenShapes.add(shapeKey)) continue;

        lines.add(
          Polyline(
            points: points,
            strokeWidth: 4.0,
            color: color.withValues(alpha: 0.85),
          ),
        );
      }
    }
    return lines;
  }

  List<StopDto> _stopsToDisplay() {
    if (_hasTwoStationFilter) {
      final from = widget.controller.fromStop!;
      final to = widget.controller.toStop!;
      final result = <StopDto>[];
      if (from.lat != null && from.lon != null) {
        result.add(from);
      }
      final isSameStop =
          (from.stopId.isNotEmpty && from.stopId == to.stopId) ||
          (from.lat == to.lat && from.lon == to.lon);
      if (!isSameStop && to.lat != null && to.lon != null) {
        result.add(to);
      }
      return result;
    }
    return widget.controller.visibleStops;
  }

  List<Marker> _buildStopMarkers() {
    final stops = _stopsToDisplay();
    const double pinWidth = 26.0;
    const double pinHeight = 32.5;

    return stops
        .map((stop) {
          final stopKey = stop.stopId.isNotEmpty
              ? stop.stopId
              : '${stop.lat}_${stop.lon}';
          final isSelected = _activeStopKey == stopKey;

          return Marker(
            point: LatLng(stop.lat!, stop.lon!),
            width: isSelected ? 220 : pinWidth,
            height: isSelected ? 60 : pinHeight,
            alignment: Alignment.topCenter,
            rotate: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.interactive
                  ? () {
                      setState(() {
                        _activeStopKey = isSelected ? null : stopKey;
                      });
                    }
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (isSelected && stop.stopName.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        stop.stopName,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  const _StopPinIcon(width: pinWidth, height: pinHeight),
                ],
              ),
            ),
          );
        })
        .toList(growable: false);
  }

  List<Marker> _buildVehicleMarkers() {
    return widget.controller.filteredVehicles
        .map((vehicle) {
          final pos = vehicle.position!;
          final routeId = vehicle.trip?.routeId;
          final route = routeId != null
              ? widget.controller.routesById[routeId]
              : null;
          final shortName = route?.routeShortName?.trim();

          return Marker(
            point: LatLng(pos.latitude!, pos.longitude!),
            width: 46,
            height: 46,
            child: VehicleMarker(
              category: route?.category ?? TransportCategory.bus,
              bearingDegrees: pos.bearingDegrees,
              routeLabel: (shortName != null && shortName.isNotEmpty)
                  ? shortName
                  : null,
              onTap: widget.interactive
                  ? () => _showVehiclePopup(vehicle)
                  : () {},
            ),
          );
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final shouldRenderStops =
            _hasTwoStationFilter || widget.controller.showStops;

        return FlutterMap(
          options: MapOptions(
            initialCenter: AppLocation.lvivCenter,
            initialZoom: widget.interactive ? 14 : 13,
            minZoom: 11,
            maxZoom: 18,
            interactionOptions: InteractionOptions(
              flags: widget.interactive
                  ? InteractiveFlag.all
                  : InteractiveFlag.none,
            ),
            cameraConstraint: CameraConstraint.contain(
              bounds: AppLocation.lvivBounds,
            ),
            onTap: (_, _) {
              FocusManager.instance.primaryFocus?.unfocus();
              if (_activeStopKey != null) {
                setState(() => _activeStopKey = null);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.lelviv.mobile',
            ),
            PolylineLayer(polylines: _buildRoutePolylines()),
            if (shouldRenderStops) MarkerLayer(markers: _buildStopMarkers()),
            MarkerLayer(markers: _buildVehicleMarkers()),
            Padding(
              padding: EdgeInsets.only(bottom: widget.attributionBottomPadding),
              child: ExpandableAttributionLayer(
                alignment: Alignment.bottomRight,
                expandedBuilder: (context) => Container(
                  margin: const EdgeInsets.only(right: 8, bottom: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.interactive ? _showOsmCopyrightDialog : null,
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        decoration: widget.interactive
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StopPinIcon extends StatelessWidget {
  const _StopPinIcon({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.markerStop,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
