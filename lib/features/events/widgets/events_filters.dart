import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/events_filter.dart';

class EventsFilters extends StatelessWidget {
  final EventsFilter filter;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;

  const EventsFilters({
    super.key,
    required this.filter,
    required this.onDateTap,
    required this.onTimeTap,
  });

  static const double _gap = 8;
  static const double _fontSize = 18;

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _dateLabel(DateTimeRange r) {
    String f(DateTime d) => '${_two(d.day)}.${_two(d.month)}';
    return r.start == r.end ? f(r.start) : '${f(r.start)}-${f(r.end)}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FilterChip(
            label: filter.dates == null
                ? AppStrings.eventsFilterDate
                : _dateLabel(filter.dates!),
            active: filter.dates != null,
            onTap: onDateTap,
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _FilterChip(
            label: filter.time?.label ?? AppStrings.eventsFilterTime,
            active: filter.time != null,
            onTap: onTimeTap,
          ),
        ),
        const SizedBox(width: _gap),
        const Expanded(
          child: _FilterChip(
            label: AppStrings.eventsFilterTopic,
            active: false,
            onTap: null,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.eventsFilterHeight / 2);
    final fg = active ? AppColors.homePrimary : Colors.white;

    return Material(
      color: active ? AppColors.homeCard : AppColors.homePrimary,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: active
            ? const BorderSide(color: AppColors.homePrimary, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: AppDimens.eventsFilterHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: EventsFilters._fontSize,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _Chevron(color: fg),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  final Color color;

  const _Chevron({required this.color});

  static const double _width = 16;
  static const double _height = 9;
  static const double _stroke = 2;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(_width, _height),
      painter: _ChevronPainter(color),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  final Color color;

  const _ChevronPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _Chevron._stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(1, 1)
      ..lineTo(size.width / 2, size.height - 1)
      ..lineTo(size.width - 1, 1);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) => old.color != color;
}
