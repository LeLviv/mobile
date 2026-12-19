import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';

enum TransportCategory {
  tram,
  bus,
  trolleybus;

  String get labelUk {
    switch (this) {
      case TransportCategory.tram:
        return AppStrings.mapTrams;
      case TransportCategory.bus:
        return AppStrings.mapBuses;
      case TransportCategory.trolleybus:
        return AppStrings.mapTrolleybuses;
    }
  }

  String get titleUk {
    switch (this) {
      case TransportCategory.tram:
        return AppStrings.mapTramsTitle;
      case TransportCategory.bus:
        return AppStrings.mapBusesTitle;
      case TransportCategory.trolleybus:
        return AppStrings.mapTrolleybusesTitle;
    }
  }

  Color get color {
    switch (this) {
      case TransportCategory.tram:
        return AppColors.mapTram;
      case TransportCategory.bus:
        return AppColors.mapBus;
      case TransportCategory.trolleybus:
        return AppColors.mapTrolleybus;
    }
  }
}

class RouteDto {
  const RouteDto({
    required this.routeId,
    this.routeShortName,
    this.routeLongName,
    this.routeType,
  });

  final String routeId;
  final String? routeShortName;
  final String? routeLongName;
  final int? routeType;

  String get displayName {
    final shortName = routeShortName?.trim();
    if (shortName != null && shortName.isNotEmpty) {
      return shortName;
    }
    final longName = routeLongName?.trim();
    if (longName != null && longName.isNotEmpty) {
      return longName;
    }
    return '—';
  }

  TransportCategory get category {
    if (routeType == 0) return TransportCategory.tram;
    if (routeType == 11 || routeType == 800) {
      return TransportCategory.trolleybus;
    }

    final normalized = (routeShortName ?? '').trim().toUpperCase();
    // In Lviv GTFS, trolleybuses use "Тр" / "Т" prefixes
    if (normalized.startsWith('ТР') ||
        normalized.startsWith('TR') ||
        normalized.startsWith('Т') ||
        normalized.startsWith('T')) {
      return TransportCategory.trolleybus;
    }
    if (normalized.startsWith('А') || normalized.startsWith('A')) {
      return TransportCategory.bus;
    }
    // Unknown types/prefixes are grouped together with buses
    return TransportCategory.bus;
  }

  String get logicalGroupKey {
    final shortName = routeShortName?.trim() ?? '';
    if (shortName.isNotEmpty) {
      return '${category.name}::short::${shortName.toUpperCase()}';
    }
    final longName = routeLongName?.trim() ?? '';
    if (longName.isNotEmpty) {
      return '${category.name}::long::${longName.toUpperCase()}';
    }
    return '${category.name}::id::$routeId';
  }

  factory RouteDto.fromJson(Map<String, dynamic> json) {
    final rawType = json['routeType'];
    return RouteDto(
      routeId: json['routeId'] as String? ?? '',
      routeShortName: json['routeShortName'] as String?,
      routeLongName: json['routeLongName'] as String?,
      routeType: rawType is int
          ? rawType
          : (rawType is num ? rawType.toInt() : int.tryParse('$rawType')),
    );
  }

  Map<String, dynamic> toJson() => {
    'routeId': routeId,
    'routeShortName': routeShortName,
    'routeLongName': routeLongName,
    'routeType': routeType,
  };
}

class RouteGroup {
  const RouteGroup({
    required this.key,
    required this.category,
    required this.shortName,
    required this.longName,
    required this.routes,
    required this.routeIds,
  });

  final String key;
  final TransportCategory category;
  final String shortName;
  final String longName;
  final List<RouteDto> routes;
  final Set<String> routeIds;

  String get displayName {
    if (shortName.isNotEmpty) return shortName;
    if (longName.isNotEmpty) return longName;
    return '—';
  }

  static List<RouteGroup> fromStaticRoutes(List<RouteDto> rawRoutes) {
    final grouped = <String, List<RouteDto>>{};
    for (final route in rawRoutes) {
      if (route.routeId.isEmpty) continue;
      grouped.putIfAbsent(route.logicalGroupKey, () => []).add(route);
    }

    final result = <RouteGroup>[];
    for (final entry in grouped.entries) {
      final members = entry.value;
      final first = members.first;
      final shortName = members
          .map((r) => r.routeShortName?.trim() ?? '')
          .firstWhere((s) => s.isNotEmpty, orElse: () => '');
      final longName = members
          .map((r) => r.routeLongName?.trim() ?? '')
          .firstWhere((s) => s.isNotEmpty, orElse: () => '');

      result.add(
        RouteGroup(
          key: entry.key,
          category: first.category,
          shortName: shortName,
          longName: longName,
          routes: List.unmodifiable(members),
          routeIds: Set.unmodifiable(members.map((r) => r.routeId)),
        ),
      );
    }

    result.sort(_compareGroups);
    return result;
  }

  static final RegExp _numberPattern = RegExp(r'(\d+)');

  static int _compareGroups(RouteGroup a, RouteGroup b) {
    final aName = a.displayName;
    final bName = b.displayName;
    final aMatch = _numberPattern.firstMatch(aName);
    final bMatch = _numberPattern.firstMatch(bName);

    if (aMatch != null && bMatch != null) {
      final aNum = int.parse(aMatch.group(1)!);
      final bNum = int.parse(bMatch.group(1)!);
      if (aNum != bNum) return aNum.compareTo(bNum);
    } else if (aMatch != null) {
      return -1;
    } else if (bMatch != null) {
      return 1;
    }
    return aName.compareTo(bName);
  }
}
