import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/core/constants/app_location.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';
import 'package:mobile/features/map/services/vehicle_service.dart';
import 'package:mobile/features/map/widgets/vehicle_details_sheet.dart';
import 'package:mobile/features/map/widgets/vehicle_marker.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.vehicleService});

  final VehicleService? vehicleService;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with WidgetsBindingObserver {
  static const Duration _pollInterval = Duration(seconds: 15);

  late final VehicleService _vehicleService;
  Timer? _pollingTimer;
  bool _isFetching = false;
  List<VehiclePosition> _vehicles = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vehicleService = widget.vehicleService ?? VehicleService();
    _loadVehicles();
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

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollInterval, (_) => _loadVehicles());
  }

  Future<void> _loadVehicles() async {
    if (_isFetching) return;
    _isFetching = true;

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
      _isFetching = false;
    }
  }

  void _showVehiclePopup(VehiclePosition vehicle) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => VehicleDetailsSheet(vehicle: vehicle),
    );
  }

  List<Marker> _buildVehicleMarkers() {
    return _vehicles.map((vehicle) {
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
    return FlutterMap(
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
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    );
  }
}
