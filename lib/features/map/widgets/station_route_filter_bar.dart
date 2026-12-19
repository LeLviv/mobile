import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_assets.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/map/controllers/transport_map_controller.dart';
import 'package:mobile/features/map/models/route_geometry_dto.dart';

enum _StationField { from, to }

class StationRouteFilterBar extends StatefulWidget {
  const StationRouteFilterBar({super.key, required this.controller});

  final TransportMapController controller;

  @override
  State<StationRouteFilterBar> createState() => _StationRouteFilterBarState();
}

class _StationRouteFilterBarState extends State<StationRouteFilterBar> {
  final TextEditingController _fromTextController = TextEditingController();
  final TextEditingController _toTextController = TextEditingController();
  final FocusNode _fromFocus = FocusNode();
  final FocusNode _toFocus = FocusNode();

  Timer? _debounce;
  _StationField? _activeField;
  List<StopDto> _suggestions = const [];

  bool get _isFocused => _fromFocus.hasFocus || _toFocus.hasFocus;

  @override
  void initState() {
    super.initState();
    _syncControllersWithState();
    _fromFocus.addListener(_handleFocusChange);
    _toFocus.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _fromFocus.removeListener(_handleFocusChange);
    _toFocus.removeListener(_handleFocusChange);
    _fromFocus.dispose();
    _toFocus.dispose();
    _fromTextController.dispose();
    _toTextController.dispose();
    super.dispose();
  }

  void _syncControllersWithState() {
    final from = widget.controller.fromStop;
    final to = widget.controller.toStop;
    if (from != null && _fromTextController.text != from.stopName) {
      _fromTextController.text = from.stopName;
    }
    if (to != null && _toTextController.text != to.stopName) {
      _toTextController.text = to.stopName;
    }
  }

  void _handleFocusChange() {
    setState(() {
      if (!_isFocused) {
        _activeField = null;
        _suggestions = const [];
      }
    });
  }

  void _onQueryChanged(_StationField field, String query) {
    _debounce?.cancel();
    setState(() => _activeField = field);

    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() => _suggestions = const []);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 280), () async {
      try {
        final results = await widget.controller.searchStops(trimmed);
        if (!mounted || _activeField != field) return;
        setState(() => _suggestions = results.take(6).toList(growable: false));
      } catch (_) {
        if (!mounted) return;
        setState(() => _suggestions = const []);
      }
    });
  }

  Future<void> _selectStop(_StationField field, StopDto stop) async {
    setState(() {
      _activeField = null;
      _suggestions = const [];
    });
    FocusScope.of(context).unfocus();

    if (field == _StationField.from) {
      _fromTextController.text = stop.stopName;
      await widget.controller.setFromStop(stop);
    } else {
      _toTextController.text = stop.stopName;
      await widget.controller.setToStop(stop);
    }
  }

  Future<void> _clearField(_StationField field) async {
    _debounce?.cancel();
    setState(() {
      _activeField = null;
      _suggestions = const [];
    });
    FocusScope.of(context).unfocus();

    final remainingFrom = field == _StationField.from
        ? null
        : widget.controller.fromStop;
    final remainingTo = field == _StationField.to
        ? null
        : widget.controller.toStop;

    if (field == _StationField.from) {
      _fromTextController.clear();
    } else {
      _toTextController.clear();
    }

    await widget.controller.clearStationFilter();
    if (remainingFrom != null) {
      await widget.controller.setFromStop(remainingFrom);
    } else if (remainingTo != null) {
      await widget.controller.setToStop(remainingTo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final isLoading = widget.controller.isSearchingConnectingRoutes;
        final focused = _isFocused;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              opacity: focused ? 1.0 : AppDimens.mapFilterUnfocusedOpacity,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: AppColors.homeCard.withValues(
                    alpha: focused ? 0.98 : 0.86,
                  ),
                  borderRadius: BorderRadius.circular(
                    AppDimens.mapFilterCardRadius,
                  ),
                  border: Border.all(
                    color: AppColors.homePrimary.withValues(
                      alpha: focused ? 1.0 : 0.75,
                    ),
                    width: AppDimens.mapFilterCardBorderWidth,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.homeShadow.withValues(
                        alpha: focused ? 0.25 : 0.12,
                      ),
                      blurRadius: focused ? 10 : 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: AppDimens.mapFilterIconColumnWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            AppAssets.routeArrow,
                            width: 20,
                            height: 18,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 3),
                          const CustomPaint(
                            size: Size(2, 15),
                            painter: _DashedLinePainter(color: AppColors.hint),
                          ),
                          const SizedBox(height: 3),
                          SvgPicture.asset(
                            AppAssets.routePin,
                            width: 16,
                            height: 23,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StationPillInput(
                            controller: _fromTextController,
                            focusNode: _fromFocus,
                            hintText: AppStrings.mapFromStopHint,
                            fillColor: AppColors.mapFilterInputFill.withValues(
                              alpha: focused ? 1.0 : 0.78,
                            ),
                            isLoading:
                                isLoading && _activeField == _StationField.from,
                            onChanged: (v) =>
                                _onQueryChanged(_StationField.from, v),
                            onClear: () => _clearField(_StationField.from),
                          ),
                          const SizedBox(height: AppDimens.mapFilterInputGap),
                          _StationPillInput(
                            controller: _toTextController,
                            focusNode: _toFocus,
                            hintText: AppStrings.mapToStopHint,
                            fillColor: AppColors.mapFilterInputFill.withValues(
                              alpha: focused ? 1.0 : 0.78,
                            ),
                            isLoading:
                                isLoading && _activeField == _StationField.to,
                            onChanged: (v) =>
                                _onQueryChanged(_StationField.to, v),
                            onClear: () => _clearField(_StationField.to),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_activeField != null && _suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                constraints: const BoxConstraints(
                  maxHeight: AppDimens.mapFilterSuggestionsMaxHeight,
                ),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(
                    AppDimens.mapFilterSuggestionsRadius,
                  ),
                  border: Border.all(
                    color: AppColors.homePrimary.withValues(alpha: 0.45),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.mapShadow,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: AppColors.mapDivider),
                  itemBuilder: (context, index) {
                    final stop = _suggestions[index];
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      leading: const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.homePrimary,
                      ),
                      title: Text(
                        stop.stopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mapFilterSuggestion,
                      ),
                      onTap: () => _selectStop(_activeField!, stop),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StationPillInput extends StatelessWidget {
  const _StationPillInput({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.fillColor,
    required this.isLoading,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Color fillColor;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.mapFilterInputHeight,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppDimens.mapFilterInputRadius),
        border: Border.all(
          color: AppColors.mapFilterInputBorder,
          width: AppDimens.mapFilterInputBorderWidth,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              cursorColor: AppColors.homePrimary,
              style: AppTextStyles.mapFilterInput,
              decoration: AppTheme.mapPlainInputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.mapFilterHint,
                contentPadding: const EdgeInsets.symmetric(vertical: 7),
              ),
              onChanged: onChanged,
            ),
          ),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.homePrimary,
                ),
              ),
            )
          else if (controller.text.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.homePrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dashHeight = 3.5;
    const dashSpace = 3.0;
    double startY = 0;

    while (startY < size.height) {
      final endY = (startY + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, endY),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
