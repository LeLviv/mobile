import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/route_geometry_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';
import 'package:mobile/features/map/services/vehicle_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransportMapController extends ChangeNotifier
    with WidgetsBindingObserver {
  TransportMapController({VehicleService? vehicleService})
    : _vehicleService = vehicleService ?? VehicleService();

  static const Duration _pollInterval = Duration(seconds: 15);
  static const String _selectedGroupsPrefsKey = 'map_selected_route_groups_v1';
  static const String _showStopsPrefsKey = 'map_show_stops';
  static const String _staticLoadedAtPrefsKey = 'map_gtfs_static_loaded_at_v1';
  static const String _cachedRoutesPrefsKey = 'map_cached_static_routes_v1';
  static const String _geometryCachePrefix = 'map_group_geometry_v1_';

  final VehicleService _vehicleService;

  Timer? _pollingTimer;
  bool _initialized = false;
  bool _isFetchingVehicles = false;
  bool _showStops = true;

  List<VehiclePosition> _vehicles = const [];
  Map<String, RouteDto> _routesById = const {};
  List<RouteGroup> _routeGroups = const [];
  Map<String, RouteGroup> _routeGroupsByKey = const {};
  Set<String> _selectedGroupKeys = {};

  final Map<String, RouteGeometryDto> _geometriesByGroupKey = {};
  final Set<String> _loadingGroupKeys = {};

  // --- Optional Station-to-Station Filter State (easy to remove) ---
  StopDto? _fromStop;
  StopDto? _toStop;
  bool _isSearchingConnectingRoutes = false;

  StopDto? get fromStop => _fromStop;
  StopDto? get toStop => _toStop;
  bool get hasStationFilter => _fromStop != null || _toStop != null;
  bool get isSearchingConnectingRoutes => _isSearchingConnectingRoutes;
  // -----------------------------------------------------------------

  Map<String, RouteDto> get routesById => _routesById;
  List<RouteGroup> get routeGroups => _routeGroups;
  Map<String, RouteGroup> get routeGroupsByKey => _routeGroupsByKey;
  Set<String> get selectedGroupKeys => Set.unmodifiable(_selectedGroupKeys);
  bool get showStops => _showStops;

  Set<String> get _selectedRawRouteIds {
    final ids = <String>{};
    for (final key in _selectedGroupKeys) {
      final group = _routeGroupsByKey[key];
      if (group != null) {
        ids.addAll(group.routeIds);
      }
    }
    return ids;
  }

  List<VehiclePosition> get filteredVehicles {
    if (_selectedGroupKeys.isEmpty) return const [];
    final allowedRouteIds = _selectedRawRouteIds;
    if (allowedRouteIds.isEmpty) return const [];

    return _vehicles
        .where((vehicle) {
          final routeId = vehicle.trip?.routeId;
          return routeId != null && allowedRouteIds.contains(routeId);
        })
        .toList(growable: false);
  }

  List<MapEntry<RouteGroup, RouteGeometryDto>> get selectedGroupGeometries {
    final entries = <MapEntry<RouteGroup, RouteGeometryDto>>[];
    for (final key in _selectedGroupKeys) {
      final group = _routeGroupsByKey[key];
      final geometry = _geometriesByGroupKey[key];
      if (group != null && geometry != null) {
        entries.add(MapEntry(group, geometry));
      }
    }
    return entries;
  }

  List<StopDto> get visibleStops {
    if (!_showStops || _selectedGroupKeys.isEmpty) return const [];
    final seenIds = <String>{};
    final result = <StopDto>[];
    for (final entry in selectedGroupGeometries) {
      for (final variant in entry.value.variants) {
        for (final stop in variant.stops) {
          if (!stop.hasValidCoordinates) continue;
          final key = stop.stopId.isNotEmpty
              ? stop.stopId
              : '${stop.lat}_${stop.lon}';
          if (seenIds.add(key)) {
            result.add(stop);
          }
        }
      }
    }
    return result;
  }

  bool hasSelectedRoutesForCategory(TransportCategory category) {
    for (final key in _selectedGroupKeys) {
      final group = _routeGroupsByKey[key];
      if (group != null && group.category == category) {
        return true;
      }
    }
    return false;
  }

  List<RouteGroup> routeGroupsForCategory(TransportCategory category) {
    return _routeGroups
        .where((group) => group.category == category)
        .toList(growable: false);
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);

    await _restorePreferencesAndCache();
    notifyListeners();

    _startPolling();
    await Future.wait([_syncStaticCatalogWithStatus(), _loadVehicles()]);
    await _ensureGeometriesLoaded(_selectedGroupKeys);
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

  Future<void> _restorePreferencesAndCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedGroups = prefs.getStringList(_selectedGroupsPrefsKey);
      if (savedGroups != null) {
        _selectedGroupKeys = savedGroups.toSet();
      }
      _showStops = prefs.getBool(_showStopsPrefsKey) ?? true;

      final cachedRoutesRaw = prefs.getString(_cachedRoutesPrefsKey);
      if (cachedRoutesRaw != null && cachedRoutesRaw.isNotEmpty) {
        final decoded = jsonDecode(cachedRoutesRaw);
        if (decoded is List) {
          final routes = [
            for (final item in decoded)
              if (item is Map<String, dynamic>) RouteDto.fromJson(item),
          ];
          _applyStaticRoutes(routes);
        }
      }

      await _loadCachedGeometriesFor(_selectedGroupKeys);
    } catch (e) {
      debugPrint('Failed to restore map preferences/cache: $e');
    }
  }

  Future<void> _syncStaticCatalogWithStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLoadedAt = prefs.getString(_staticLoadedAtPrefsKey);
      final status = await _vehicleService.fetchStaticStatus();
      final remoteLoadedAt = status.loadedAt?.toIso8601String();

      final isCacheStale =
          status.loaded &&
          remoteLoadedAt != null &&
          savedLoadedAt != remoteLoadedAt;

      if (isCacheStale) {
        await _invalidateStaticCache(prefs, newLoadedAt: remoteLoadedAt);
      }

      if (isCacheStale || _routeGroups.isEmpty) {
        await _loadRoutes(prefs: prefs);
      }
    } catch (e) {
      debugPrint('Static status check error: $e');
      if (_routeGroups.isEmpty) {
        await _loadRoutes();
      }
    }
  }

  Future<void> _invalidateStaticCache(
    SharedPreferences prefs, {
    required String newLoadedAt,
  }) async {
    _geometriesByGroupKey.clear();
    final keysToRemove = prefs
        .getKeys()
        .where(
          (k) =>
              k.startsWith(_geometryCachePrefix) || k == _cachedRoutesPrefsKey,
        )
        .toList(growable: false);

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }
    await prefs.setString(_staticLoadedAtPrefsKey, newLoadedAt);
    notifyListeners();
  }

  void _applyStaticRoutes(List<RouteDto> routes) {
    final byId = {for (final r in routes) r.routeId: r};
    final groups = RouteGroup.fromStaticRoutes(routes);
    final groupsByKey = {for (final g in groups) g.key: g};

    _routesById = byId;
    _routeGroups = groups;
    _routeGroupsByKey = groupsByKey;
  }

  Future<void> _saveSelectedGroups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _selectedGroupsPrefsKey,
        _selectedGroupKeys.toList(growable: false),
      );
    } catch (e) {
      debugPrint('Failed to save selected route groups: $e');
    }
  }

  Future<void> toggleStops() async {
    _showStops = !_showStops;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_showStopsPrefsKey, _showStops);
    } catch (e) {
      debugPrint('Failed to save stops toggle: $e');
    }
  }

  Future<void> updateCategorySelection(
    TransportCategory category,
    Set<String> selectedGroupKeysForCategory,
  ) async {
    final nextSelection = <String>{
      for (final key in _selectedGroupKeys)
        if (_routeGroupsByKey[key]?.category != category) key,
      ...selectedGroupKeysForCategory,
    };

    _selectedGroupKeys = nextSelection;
    notifyListeners();

    await Future.wait([
      _saveSelectedGroups(),
      _ensureGeometriesLoaded(_selectedGroupKeys),
    ]);
  }

  Future<void> _loadRoutes({SharedPreferences? prefs}) async {
    try {
      final routes = await _vehicleService.fetchRoutes();
      _applyStaticRoutes(routes);

      final validKeys = _selectedGroupKeys
          .where(_routeGroupsByKey.containsKey)
          .toSet();
      final selectionChanged = validKeys.length != _selectedGroupKeys.length;
      if (selectionChanged) {
        _selectedGroupKeys = validKeys;
      }
      notifyListeners();

      final storage = prefs ?? await SharedPreferences.getInstance();
      await storage.setString(
        _cachedRoutesPrefsKey,
        jsonEncode(routes.map((r) => r.toJson()).toList(growable: false)),
      );
      if (selectionChanged) {
        await _saveSelectedGroups();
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
      _vehicles = feed.vehicles
          .where((vehicle) => vehicle.hasValidCoordinates)
          .toList(growable: false);
      notifyListeners();
    } catch (e) {
      debugPrint('Vehicle positions request error: $e');
    } finally {
      _isFetchingVehicles = false;
    }
  }

  Future<void> _loadCachedGeometriesFor(Set<String> groupKeys) async {
    if (groupKeys.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in groupKeys) {
        if (_geometriesByGroupKey.containsKey(key)) continue;
        final raw = prefs.getString('$_geometryCachePrefix$key');
        if (raw == null || raw.isEmpty) continue;
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _geometriesByGroupKey[key] = RouteGeometryDto.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Failed to load cached route geometries: $e');
    }
  }

  Future<void> _ensureGeometriesLoaded(Set<String> groupKeys) async {
    await _loadCachedGeometriesFor(groupKeys);
    notifyListeners();

    final missing = groupKeys
        .where(
          (key) =>
              _routeGroupsByKey.containsKey(key) &&
              !_geometriesByGroupKey.containsKey(key) &&
              !_loadingGroupKeys.contains(key),
        )
        .toList(growable: false);

    if (missing.isEmpty) return;

    await Future.wait(missing.map(_fetchAndCacheGroupGeometry));
  }

  Future<void> _fetchAndCacheGroupGeometry(String groupKey) async {
    final group = _routeGroupsByKey[groupKey];
    if (group == null || group.routes.isEmpty) return;

    _loadingGroupKeys.add(groupKey);
    try {
      RouteGeometryDto? resolved;
      for (final candidate in group.routes) {
        try {
          final geometry = await _vehicleService.fetchRouteGeometry(
            candidate.routeId,
          );
          resolved = geometry;
          if (geometry.variants.isNotEmpty) {
            break;
          }
        } catch (_) {
          // Try next vehicle routeId in the group if this one fails
        }
      }

      if (resolved == null) return;

      _geometriesByGroupKey[groupKey] = resolved;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_geometryCachePrefix$groupKey',
        jsonEncode(resolved.toJson()),
      );
    } catch (e) {
      debugPrint('Route geometry request error ($groupKey): $e');
    } finally {
      _loadingGroupKeys.remove(groupKey);
    }
  }

  // =========================================================================
  // Optional Station-to-Station Route Filter (easy to remove/modify)
  // =========================================================================

  Future<List<StopDto>> searchStops(String query) {
    return _vehicleService.fetchStops(query: query, deduplicate: true);
  }

  Future<void> setFromStop(StopDto? stop) async {
    _fromStop = stop;
    notifyListeners();
    await _applyStationPairFilterIfReady();
  }

  Future<void> setToStop(StopDto? stop) async {
    _toStop = stop;
    notifyListeners();
    await _applyStationPairFilterIfReady();
  }

  Future<void> clearStationFilter() async {
    _fromStop = null;
    _toStop = null;
    _selectedGroupKeys = {};
    notifyListeners();
    await _saveSelectedGroups();
  }

  Future<void> _applyStationPairFilterIfReady() async {
    final from = _fromStop;
    final to = _toStop;
    if (from == null || to == null) return;

    _isSearchingConnectingRoutes = true;
    notifyListeners();

    try {
      final matchingFeed = await _vehicleService.fetchVehiclesBetweenStops(
        fromStopId: from.stopId,
        toStopId: to.stopId,
        requireStopOrder: true,
      );

      // Ignore stale results if the user cleared or changed stops mid-request
      if (_fromStop?.stopId != from.stopId || _toStop?.stopId != to.stopId) {
        return;
      }

      final matchedGroupKeys = <String>{};
      for (final vehicle in matchingFeed.vehicles) {
        final routeId = vehicle.trip?.routeId;
        if (routeId == null) continue;
        final route = _routesById[routeId];
        if (route != null &&
            _routeGroupsByKey.containsKey(route.logicalGroupKey)) {
          matchedGroupKeys.add(route.logicalGroupKey);
        }
      }

      // Also check any already-cached route geometries that connect these two stops
      final fromName = from.stopName.trim().toLowerCase();
      final toName = to.stopName.trim().toLowerCase();
      for (final entry in _geometriesByGroupKey.entries) {
        for (final variant in entry.value.variants) {
          final fromIdx = variant.stops.indexWhere(
            (s) =>
                s.stopId == from.stopId ||
                (fromName.isNotEmpty &&
                    s.stopName.trim().toLowerCase() == fromName),
          );
          if (fromIdx == -1) continue;
          final toIdx = variant.stops.indexWhere(
            (s) =>
                s.stopId == to.stopId ||
                (toName.isNotEmpty &&
                    s.stopName.trim().toLowerCase() == toName),
            fromIdx + 1,
          );
          if (toIdx != -1) {
            matchedGroupKeys.add(entry.key);
            break;
          }
        }
      }

      _selectedGroupKeys = matchedGroupKeys;
      notifyListeners();

      await Future.wait([
        _saveSelectedGroups(),
        _ensureGeometriesLoaded(_selectedGroupKeys),
      ]);
    } catch (e) {
      debugPrint('Station-to-station route filter error: $e');
    } finally {
      _isSearchingConnectingRoutes = false;
      notifyListeners();
    }
  }
}
