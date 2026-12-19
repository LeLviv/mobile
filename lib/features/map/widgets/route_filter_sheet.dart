import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_assets.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/map/models/route_dto.dart';

class RouteFilterSheet extends StatefulWidget {
  const RouteFilterSheet({
    super.key,
    required this.category,
    required this.routes,
    required this.selectedGroupKeys,
    required this.onApply,
  });

  final TransportCategory category;
  final List<RouteGroup> routes;
  final Set<String> selectedGroupKeys;
  final ValueChanged<Set<String>> onApply;

  @override
  State<RouteFilterSheet> createState() => _RouteFilterSheetState();
}

class _RouteFilterSheetState extends State<RouteFilterSheet> {
  late final Set<String> _initialSelection;
  late Set<String> _draftSelection;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final validKeys = widget.routes.map((r) => r.key).toSet();
    _initialSelection = widget.selectedGroupKeys.intersection(validKeys);
    _draftSelection = Set<String>.from(_initialSelection);
  }

  bool get _hasChanges =>
      _draftSelection.length != _initialSelection.length ||
      !_draftSelection.containsAll(_initialSelection);

  List<RouteGroup> get _filteredRoutes {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return widget.routes;
    return widget.routes
        .where((route) {
          final shortName = route.shortName.toLowerCase();
          final longName = route.longName.toLowerCase();
          return shortName.contains(q) || longName.contains(q);
        })
        .toList(growable: false);
  }

  void _toggleRoute(String groupKey) {
    setState(() {
      if (_draftSelection.contains(groupKey)) {
        _draftSelection.remove(groupKey);
      } else {
        _draftSelection.add(groupKey);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRoutes;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final availableHeight = (screenHeight - viewInsets.bottom).clamp(
      AppDimens.mapSheetMinAvailableHeight,
      screenHeight,
    );
    final maxSheetHeight =
        availableHeight *
        (viewInsets.bottom > 0
            ? AppDimens.mapSheetKeyboardMaxHeightFactor
            : AppDimens.mapSheetMaxHeightFactor);
    final bottomPadding = viewInsets.bottom > 0
        ? AppDimens.smallGap
        : AppDimens.mapSheetPaddingBottom +
              MediaQuery.paddingOf(context).bottom;
    final hasChanges = _hasChanges;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        padding: EdgeInsets.fromLTRB(
          AppDimens.mapSheetPaddingH,
          AppDimens.mapSheetPaddingTop,
          AppDimens.mapSheetPaddingH,
          bottomPadding,
        ),
        decoration: const BoxDecoration(
          color: AppColors.homeCard,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.mapSheetRadius),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppDimens.mapSheetHandleWidth,
              height: AppDimens.mapSheetHandleHeight,
              decoration: BoxDecoration(
                color: AppColors.homePrimary,
                borderRadius: BorderRadius.circular(
                  AppDimens.mapSheetHandleRadius,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.homeShadow,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spaceM),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    widget.category.titleUk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mapSheetTitle,
                  ),
                ),
                const SizedBox(width: AppDimens.smallGap),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() => _draftSelection.clear());
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      AppStrings.mapClear,
                      style: AppTextStyles.mapSheetAction,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.smallGap),
            Container(
              height: AppDimens.mapSearchHeight,
              padding: const EdgeInsets.only(left: 18, right: 14),
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.homeShadow,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      cursorColor: AppColors.homePrimary,
                      style: AppTextStyles.mapSearchInput,
                      decoration: AppTheme.mapPlainInputDecoration(
                        hintText: AppStrings.mapSearchRouteHint,
                        hintStyle: AppTextStyles.mapSearchHint,
                        contentPadding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                    ),
                  ),
                  const SizedBox(width: AppDimens.formFieldGap),
                  SvgPicture.asset(
                    AppAssets.searchIcon,
                    width: AppDimens.mapSearchIconSize,
                    height: AppDimens.mapSearchIconSize,
                    colorFilter: const ColorFilter.mode(
                      AppColors.hint,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.smallGap),
            Flexible(
              child: filtered.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppDimens.spaceL),
                      child: Text(
                        AppStrings.mapRoutesNotFound,
                        style: AppTextStyles.mapEmptyState,
                      ),
                    )
                  : Stack(
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.only(
                            top: 4,
                            bottom: AppDimens.mapSheetListFadeHeight,
                          ),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final route = filtered[index];
                            final isSelected = _draftSelection.contains(
                              route.key,
                            );
                            final subtitle = route.longName;
                            return _RouteCheckboxTile(
                              title: route.displayName,
                              subtitle:
                                  (subtitle.isNotEmpty &&
                                      subtitle != route.displayName)
                                  ? subtitle
                                  : null,
                              selected: isSelected,
                              onTap: () => _toggleRoute(route.key),
                            );
                          },
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: AppDimens.mapSheetListFadeHeight,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.homeCard.withValues(alpha: 0),
                                    AppColors.homeCard,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: AppDimens.formFieldGap),
            ElevatedButton(
              style: AppTheme.mapApplyButtonStyle(),
              onPressed: hasChanges
                  ? () {
                      widget.onApply(Set<String>.from(_draftSelection));
                      Navigator.of(context).pop();
                    }
                  : null,
              child: const Text(AppStrings.mapApply),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCheckboxTile extends StatelessWidget {
  const _RouteCheckboxTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimens.mapRouteItemPaddingV,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mapRouteCode,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mapRouteName,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.smallGap),
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: AppDimens.mapCheckboxSize,
              height: AppDimens.mapCheckboxSize,
              decoration: BoxDecoration(
                color: selected ? AppColors.homePrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(
                  AppDimens.mapCheckboxRadius,
                ),
                border: Border.all(
                  color: AppColors.homePrimary,
                  width: AppDimens.mapCheckboxBorderWidth,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: AppDimens.mapCheckboxCheckSize,
                      color: AppColors.homeOnPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
