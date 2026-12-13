import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_scale.dart';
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
  late Set<String> _draftSelection;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final validKeys = widget.routes.map((r) => r.key).toSet();
    _draftSelection = widget.selectedGroupKeys.intersection(validKeys);
  }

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
    final s = AppScale(context);
    final filtered = _filteredRoutes;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final availableHeight = (screenHeight - viewInsets.bottom).clamp(
      260.0,
      screenHeight,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: availableHeight * 0.85),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              s.w(0.03),
              AppDimens.screenPadding,
              s.w(0.035),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.loginAccent.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                SizedBox(height: s.w(0.03)),
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: widget.category.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.category.titleUk,
                        style: TextStyle(
                          fontFamily: 'LibreFranklin',
                          fontSize: s.font(0.055),
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    if (_draftSelection.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() => _draftSelection.clear());
                        },
                        child: const Text(AppStrings.mapClear),
                      ),
                  ],
                ),
                SizedBox(height: s.w(0.02)),
                TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.mapSearchRouteHint,
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.fieldFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
                SizedBox(height: s.w(0.02)),
                Flexible(
                  child: filtered.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            AppStrings.mapRoutesNotFound,
                            style: TextStyle(color: AppColors.primary),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final route = filtered[index];
                            final isSelected = _draftSelection.contains(
                              route.key,
                            );
                            final subtitle = route.longName;
                            return Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                value: isSelected,
                                activeColor: widget.category.color,
                                title: Text(
                                  route.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                subtitle:
                                    (subtitle.isNotEmpty &&
                                        subtitle != route.displayName)
                                    ? Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                onChanged: (_) => _toggleRoute(route.key),
                              ),
                            );
                          },
                        ),
                ),
                SizedBox(height: s.w(0.025)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.category.color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      widget.onApply(Set<String>.from(_draftSelection));
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      _draftSelection.isEmpty
                          ? AppStrings.mapDone
                          : '${AppStrings.mapApply} (${_draftSelection.length})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
