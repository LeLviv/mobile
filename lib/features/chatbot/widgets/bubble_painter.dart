import 'package:flutter/material.dart';

class BubblePainter extends CustomPainter {
  final Color color;
  final bool isUser;
  final double radius;
  final double tailHeight;

  const BubblePainter({
    required this.color,
    required this.isUser,
    this.radius = 20,
    this.tailHeight = 28,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bodyHeight = size.height - tailHeight;

    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, bodyHeight),
          Radius.circular(radius),
        ),
      );

    double x(double v) => isUser ? size.width - v : v;

    final tip = tailHeight;
    final r = tailHeight * 0.4;

    const baseLeft = 32.0;
    const baseRight = 84.0;
    const tipX = 10.0;

    final tail = Path()
      ..moveTo(x(baseLeft), bodyHeight - 2)
      ..lineTo(x(tipX + r * 0.6), bodyHeight + tip - r * 0.8)
      ..quadraticBezierTo(
        x(tipX),
        bodyHeight + tip,
        x(tipX + r * 1.6),
        bodyHeight + tip - r * 0.2,
      )
      ..lineTo(x(baseRight), bodyHeight - 2)
      ..close();

    final bubble = Path.combine(PathOperation.union, body, tail);
    canvas.drawPath(bubble, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant BubblePainter old) =>
      old.color != color ||
          old.isUser != isUser ||
          old.radius != radius ||
          old.tailHeight != tailHeight;
}