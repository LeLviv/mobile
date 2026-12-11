import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

class EventsFilters extends StatelessWidget {
  final VoidCallback? onDateTap;
  final VoidCallback? onTimeTap;
  final VoidCallback? onTopicTap;

  const EventsFilters({
    super.key,
    this.onDateTap,
    this.onTimeTap,
    this.onTopicTap,
  });

  static const double _gap = 8;
  static const double _fontSize = 18;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FilterChip(
            label: AppStrings.eventsFilterDate,
            onTap: onDateTap,
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _FilterChip(
            label: AppStrings.eventsFilterTime,
            onTap: onTimeTap,
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _FilterChip(
            label: AppStrings.eventsFilterTopic,
            onTap: onTopicTap,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _FilterChip({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.eventsFilterHeight / 2);

    return Material(
      color: AppColors.homePrimary,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: AppDimens.eventsFilterHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: EventsFilters._fontSize,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const _Chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  static const double _width = 16;
  static const double _height = 9;
  static const double _stroke = 2;

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(_width, _height),
      painter: _ChevronPainter(),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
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
  bool shouldRepaint(covariant _ChevronPainter old) => false;
}
