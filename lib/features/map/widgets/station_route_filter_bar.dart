import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/theme/app_colors.dart';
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
    if (!_fromFocus.hasFocus && !_toFocus.hasFocus) {
      setState(() {
        _activeField = null;
        _suggestions = const [];
      });
    }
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

  Future<void> _clearAll() async {
    _debounce?.cancel();
    _fromTextController.clear();
    _toTextController.clear();
    setState(() {
      _activeField = null;
      _suggestions = const [];
    });
    FocusScope.of(context).unfocus();
    await widget.controller.clearStationFilter();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final hasAnyText =
            _fromTextController.text.isNotEmpty ||
            _toTextController.text.isNotEmpty ||
            widget.controller.hasStationFilter;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3EE),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StationInputField(
                          controller: _fromTextController,
                          focusNode: _fromFocus,
                          hintText: AppStrings.mapFromStopHint,
                          dotColor: const Color(0xFF33C24D),
                          onChanged: (v) =>
                              _onQueryChanged(_StationField.from, v),
                        ),
                        const Divider(height: 6, thickness: 0.8),
                        _StationInputField(
                          controller: _toTextController,
                          focusNode: _toFocus,
                          hintText: AppStrings.mapToStopHint,
                          dotColor: const Color(0xFFF4362C),
                          onChanged: (v) =>
                              _onQueryChanged(_StationField.to, v),
                        ),
                      ],
                    ),
                  ),
                  if (widget.controller.isSearchingConnectingRoutes)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (hasAnyText)
                    IconButton(
                      tooltip: AppStrings.mapClearStationsTooltip,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFFD95338),
                        size: 22,
                      ),
                      onPressed: _clearAll,
                    ),
                ],
              ),
            ),
            if (_activeField != null && _suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                constraints: const BoxConstraints(maxHeight: 190),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final stop = _suggestions[index];
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      leading: const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Color(0xFFF4362C),
                      ),
                      title: Text(
                        stop.stopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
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

class _StationInputField extends StatelessWidget {
  const _StationInputField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.dotColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Color dotColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontSize: 13,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
