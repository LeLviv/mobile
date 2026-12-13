import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_colors.dart';

class VehicleMarker extends StatelessWidget {
  const VehicleMarker({
    super.key,
    required this.bearingDegrees,
    required this.onTap,
  });

  final double? bearingDegrees;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final angleRadians = (bearingDegrees ?? 0.0) * (math.pi / 180.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Transform.rotate(
          angle: angleRadians,
          child: CustomPaint(
            size: const Size(26, 26),
            painter: _ArrowTrianglePainter(
              fillColor: bearingDegrees != null
                  ? AppColors.blue
                  : AppColors.primary,
              borderColor: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowTrianglePainter extends CustomPainter {
  const _ArrowTrianglePainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.5, h * 0.08) // Tip (North)
      ..lineTo(w * 0.88, h * 0.88) // Bottom-right wing
      ..lineTo(w * 0.5, h * 0.70) // Inner tail notch
      ..lineTo(w * 0.12, h * 0.88) // Bottom-left wing
      ..close();

    canvas.drawShadow(path, Colors.black54, 3.0, false);

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ArrowTrianglePainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}
