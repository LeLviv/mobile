import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_location.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';
import 'package:mobile/features/map/services/vehicle_service.dart';
import 'package:mobile/features/map/widgets/route_filter_sheet.dart';
import 'package:mobile/features/map/widgets/vehicle_details_sheet.dart';
import 'package:mobile/features/map/widgets/vehicle_marker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.vehicleService});

  final VehicleService? vehicleService;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  static const Duration _pollInterval = Duration(seconds: 15);
  static const String _selectedRoutesPrefsKey = 'map_selected_route_ids';

  late final VehicleService _vehicleService;
  Timer? _pollingTimer;
  bool _isFetchingVehicles = false;
  bool _isRefreshing = false;

  List<VehiclePosition> _vehicles = const [];
  List<RouteDto> _routes = const [];
  Map<String, RouteDto> _routesById = const {};
  Set<String> _selectedRouteIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vehicleService = widget.vehicleService ?? VehicleService();
    _initData();
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadVehicles();
      _startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  Future<void> _initData() async {
    await _restoreSelectedRoutes();
    await Future.wait([_loadRoutes(), _loadVehicles()]);
  }

  Future<void> _restoreSelectedRoutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_selectedRoutesPrefsKey);
      if (saved != null && mounted) {
        setState(() {
          _selectedRouteIds = saved.toSet();
        });
      }
    } catch (e) {
      debugPrint('Failed to restore selected routes: $e');
    }
  }

  Future<void> _saveSelectedRoutes(Set<String> routeIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_selectedRoutesPrefsKey, routeIds.toList());
    } catch (e) {
      debugPrint('Failed to save selected routes: $e');
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollInterval, (_) => _loadVehicles());
  }

  Future<void> _loadRoutes() async {
    try {
      final routes = await _vehicleService.fetchRoutes();
      if (!mounted) return;

      final byId = {for (final r in routes) r.routeId: r};
      final validIds = _selectedRouteIds.where(byId.containsKey).toSet();
      final selectionChanged = validIds.length != _selectedRouteIds.length;

      setState(() {
        _routes = routes;
        _routesById = byId;
        if (selectionChanged) {
          _selectedRouteIds = validIds;
        }
      });

      if (selectionChanged) {
        await _saveSelectedRoutes(validIds);
      }
    } catch (e) {
      debugPrint('Routes request error: $e');
    }
  }

  Future<void> _loadVehicles() async {
    if (_isFetchingVehicles) return;
    _isFetchingVehicles = true;

    try {
      final feed = await _vehicleService.fetchVehicles();
      if (!mounted) return;
      setState(() {
        _vehicles = feed.vehicles
            .where((vehicle) => vehicle.hasValidCoordinates)
            .toList();
      });
    } catch (e) {
      debugPrint('Vehicle positions request error: $e');
    } finally {
      _isFetchingVehicles = false;
    }
  }

  Future<void> _refreshAll() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await Future.wait([_loadRoutes(), _loadVehicles()]);
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  List<VehiclePosition> get _filteredVehicles {
    if (_selectedRouteIds.isEmpty) return _vehicles;
    return _vehicles.where((vehicle) {
      final routeId = vehicle.trip?.routeId;
      return routeId != null && _selectedRouteIds.contains(routeId);
    }).toList();
  }

  void _showRouteFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => RouteFilterSheet(
        routes: _routes,
        selectedRouteIds: _selectedRouteIds,
        onApply: (newSelection) {
          setState(() {
            _selectedRouteIds = newSelection;
          });
          _saveSelectedRoutes(newSelection);
        },
      ),
    );
  }

  void _showVehiclePopup(VehiclePosition vehicle) {
    final routeId = vehicle.trip?.routeId;
    final route = routeId != null ? _routesById[routeId] : null;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => VehicleDetailsSheet(vehicle: vehicle, route: route),
    );
  }

  List<Marker> _buildVehicleMarkers() {
    return _filteredVehicles.map((vehicle) {
      final pos = vehicle.position!;
      return Marker(
        point: LatLng(pos.latitude!, pos.longitude!),
        width: 36,
        height: 36,
        child: VehicleMarker(
          bearingDegrees: pos.bearingDegrees,
          onTap: () => _showVehiclePopup(vehicle),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = _selectedRouteIds.isNotEmpty;

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: AppLocation.lvivCenter,
            initialZoom: 14,
            minZoom: 11,
            maxZoom: 18,
            cameraConstraint: CameraConstraint.contain(
              bounds: AppLocation.lvivBounds,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.lelviv.mobile',
            ),
            MarkerLayer(markers: _buildVehicleMarkers()),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        Positioned(
          top: 12,
          right: 12,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapActionButton(
                  icon: Icons.filter_list_rounded,
                  tooltip: 'Filter routes',
                  isActive: hasActiveFilter,
                  onTap: _showRouteFilterSheet,
                ),
                const SizedBox(height: 10),
                _MapActionButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Refresh map data',
                  isLoading: _isRefreshing,
                  onTap: _refreshAll,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
    this.isLoading = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.blue : AppColors.fieldFill,
      elevation: 4,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: isLoading ? null : onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.primary,
                      ),
                    )
                  : Icon(
                      icon,
                      color: isActive ? AppColors.text : AppColors.primary,
                      size: 24,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
