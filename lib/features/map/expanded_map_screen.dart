import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_assets.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/map/controllers/transport_map_controller.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/widgets/route_filter_sheet.dart';
import 'package:mobile/features/map/widgets/station_route_filter_bar.dart';
import 'package:mobile/features/map/widgets/transport_map_view.dart';
import 'package:mobile/features/map/widgets/vehicle_marker.dart';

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
      backgroundColor: AppColors.homeCard,
      shape: AppTheme.mapSheetShape,
      builder: (_) => RouteFilterSheet(
        category: category,
        routes: controller.routeGroupsForCategory(category),
        selectedGroupKeys: controller.selectedGroupKeys,
        onApply: (keys) => controller.updateCategorySelection(category, keys),
      ),
    );
  }

  String? _badgeLabelForCategory(TransportCategory category) {
    final selectedKeys = controller.selectedGroupKeys;
    final selectedGroups = controller
        .routeGroupsForCategory(category)
        .where((group) => selectedKeys.contains(group.key))
        .toList(growable: false);

    if (selectedGroups.length != 1) {
      return null;
    }

    final shortName = selectedGroups.first.shortName.trim();
    return shortName.isNotEmpty ? shortName : null;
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
              attributionBottomPadding: AppDimens.mapAttributionBottomExpanded,
            ),
          ),
          // Top bar: Back button + inline Station-to-Station filter
          Positioned(
            top: AppDimens.mapTopBarTop,
            left: AppDimens.mapTopBarLeft,
            right: AppDimens.mapTopBarRight,
            child: SafeArea(
              bottom: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding: EdgeInsets.all(AppDimens.formFieldGap),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.homePrimary,
                          size: AppDimens.mapBackIconSize,
                        ),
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
            left: AppDimens.mapBottomBarMargin,
            right: AppDimens.mapBottomBarMargin,
            bottom: AppDimens.mapBottomBarMargin,
            child: SafeArea(
              top: false,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final stopsEnabled = controller.showStops;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.mapBottomBarPaddingH,
                      vertical: AppDimens.mapBottomBarPaddingV,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.homeCard,
                      borderRadius: BorderRadius.circular(
                        AppDimens.mapBottomBarRadius,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.mapShadow,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        for (final category in TransportCategory.values)
                          Expanded(
                            child: _BottomCategoryItem(
                              category: category,
                              label: category.labelUk,
                              badgeText: _badgeLabelForCategory(category),
                              isActive: controller.hasSelectedRoutesForCategory(
                                category,
                              ),
                              onTap: () =>
                                  _openCategorySheet(context, category),
                            ),
                          ),
                        Expanded(
                          child: _BottomStopItem(
                            label: AppStrings.mapStops,
                            isActive: stopsEnabled,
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

class _BottomCategoryItem extends StatelessWidget {
  const _BottomCategoryItem({
    required this.category,
    required this.label,
    required this.badgeText,
    required this.isActive,
    required this.onTap,
  });

  final TransportCategory category;
  final String label;
  final String? badgeText;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
            style: isActive
                ? AppTextStyles.mapBottomBarLabelActive
                : AppTextStyles.mapBottomBarLabel,
          ),
          const SizedBox(height: 6),
          TransportMarkerBadge(
            category: category,
            label: badgeText,
            bearingDegrees: 180,
            width: AppDimens.mapBottomBadgeWidth,
            height: AppDimens.mapBottomBadgeHeight,
            textStyle: AppTextStyles.mapBottomBadge,
          ),
        ],
      ),
    );
  }
}

class _BottomStopItem extends StatelessWidget {
  const _BottomStopItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
            style: isActive
                ? AppTextStyles.mapBottomBarLabelActive
                : AppTextStyles.mapBottomBarLabelInactive,
          ),
          const SizedBox(height: 6),
          SvgPicture.asset(
            isActive ? AppAssets.markerStop : AppAssets.markerStopInactive,
            width: AppDimens.mapBottomStopWidth,
            height: AppDimens.mapBottomStopHeight,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
