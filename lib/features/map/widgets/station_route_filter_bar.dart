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

  static const Color _accentTerracotta = Color(0xFFD95338);
  static const Color _cardBackground = Color(0xFFFDF1EC);
  static const Color _inputFill = Color(0xFFFAF3F0);
  static const Color _inputBorder = Color(0xFFB5AEAB);
  static const Color _hintColor = Color(0xFFB0A8A5);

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

    if (field == _StationField.from) {
      _fromTextController.clear();
    } else {
      _toTextController.clear();
    }

    if (_fromTextController.text.isEmpty && _toTextController.text.isEmpty) {
      await widget.controller.clearStationFilter();
    } else {
      await widget.controller.clearStationFilter();
      if (_fromTextController.text.isEmpty && widget.controller.toStop != null) {
        await widget.controller.setToStop(widget.controller.toStop!);
      } else if (_toTextController.text.isEmpty &&
          widget.controller.fromStop != null) {
        await widget.controller.setFromStop(widget.controller.fromStop!);
      }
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
              opacity: focused ? 1.0 : 0.68,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: _cardBackground.withValues(alpha: focused ? 0.98 : 0.86),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _accentTerracotta.withValues(
                      alpha: focused ? 1.0 : 0.75,
                    ),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: focused ? 0.14 : 0.06,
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
                      width: 22,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomPaint(
                            size: const Size(18, 18),
                            painter: _NavigationArrowPainter(
                              color: _accentTerracotta,
                            ),
                          ),
                          const SizedBox(height: 3),
                          CustomPaint(
                            size: const Size(2, 16),
                            painter: _DashedLinePainter(color: _hintColor),
                          ),
                          const SizedBox(height: 3),
                          CustomPaint(
                            size: const Size(18, 20),
                            painter: _DestinationPinPainter(
                              color: _accentTerracotta,
                            ),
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
                            borderColor: _inputBorder,
                            fillColor: _inputFill.withValues(
                              alpha: focused ? 1.0 : 0.78,
                            ),
                            hintColor: _hintColor,
                            accentColor: _accentTerracotta,
                            isLoading:
                            isLoading && _activeField == _StationField.from,
                            onChanged: (v) =>
                                _onQueryChanged(_StationField.from, v),
                            onClear: () => _clearField(_StationField.from),
                          ),
                          const SizedBox(height: 7),
                          _StationPillInput(
                            controller: _toTextController,
                            focusNode: _toFocus,
                            hintText: AppStrings.mapToStopHint,
                            borderColor: _inputBorder,
                            fillColor: _inputFill.withValues(
                              alpha: focused ? 1.0 : 0.78,
                            ),
                            hintColor: _hintColor,
                            accentColor: _accentTerracotta,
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
                constraints: const BoxConstraints(maxHeight: 190),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _accentTerracotta.withValues(alpha: 0.45),
                  ),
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
                        color: _accentTerracotta,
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

class _StationPillInput extends StatelessWidget {
  const _StationPillInput({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.borderColor,
    required this.fillColor,
    required this.hintColor,
    required this.accentColor,
    required this.isLoading,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Color borderColor;
  final Color fillColor;
  final Color hintColor;
  final Color accentColor;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                filled: false,
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: hintColor,
                ),
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 7),
              ),
              onChanged: onChanged,
            ),
          ),
          if (isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accentColor,
                ),
              ),
            )
          else if (controller.text.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: accentColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavigationArrowPainter extends CustomPainter {
  const _NavigationArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.92, h * 0.08)
      ..lineTo(w * 0.08, h * 0.44)
      ..lineTo(w * 0.46, h * 0.54)
      ..lineTo(w * 0.56, h * 0.92)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NavigationArrowPainter oldDelegate) =>
      oldDelegate.color != color;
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

class _DestinationPinPainter extends CustomPainter {
  const _DestinationPinPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final radius = w * 0.42;
    final center = Offset(w / 2, radius + 1);

    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.78, center.dy + radius * 0.55)
      ..lineTo(w / 2, h)
      ..lineTo(center.dx + radius * 0.78, center.dy + radius * 0.55)
      ..close();

    canvas.drawPath(
      pinPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius * 0.42,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _DestinationPinPainter oldDelegate) =>
      oldDelegate.color != color;
}