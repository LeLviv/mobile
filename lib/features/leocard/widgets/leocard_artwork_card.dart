import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Stylized Flutter rendering of the Lviv Personalized LeoCard graphic
/// matching the royal-blue & magenta skyline Figma artwork.
class LeocardArtworkCard extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;
  final bool showAddButton;
  final String? semanticsLabel;

  const LeocardArtworkCard({
    super.key,
    this.onTap,
    this.onAddTap,
    this.showAddButton = true,
    this.semanticsLabel,
  });

  static const double cardRadius = 24.0;
  static const double aspectRatio = 1.64;

  static const _cardBlue = Color(0xFF1C43A6);
  static const _skylineMagenta = Color(0xFFA61B80);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semanticsLabel ?? 'Картка ЛеоКарт Персоналізований',
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Container(
          decoration: BoxDecoration(
            color: _cardBlue,
            borderRadius: BorderRadius.circular(cardRadius),
            boxShadow: const [
              BoxShadow(
                color: AppColors.mapShadowLight,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              final wordFontSize = (w * 0.082).clamp(18.0, 34.0);
              final badgeFontSize = (w * 0.042).clamp(11.0, 17.0);

              return Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(
                    painter: _LeocardSkylinePainter(
                      lineColor: _skylineMagenta,
                    ),
                  ),
                  CustomPaint(
                    painter: _LeocardTramsPainter(),
                  ),
                  // "ЛЕО" and "КАРТ" centered inside left and right tram frames
                  Positioned(
                    left: w * 0.145,
                    top: h * 0.315,
                    width: w * 0.34,
                    height: h * 0.30,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: w * 0.02),
                          child: Text(
                            'ЛЕО',
                            style: TextStyle(
                              fontFamily: 'LibreFranklin',
                              fontWeight: FontWeight.w900,
                              fontSize: wordFontSize,
                              color: Colors.white,
                              height: 1.0,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: w * 0.495,
                    top: h * 0.315,
                    width: w * 0.36,
                    height: h * 0.30,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: w * 0.02),
                          child: Text(
                            'КАРТ',
                            style: TextStyle(
                              fontFamily: 'LibreFranklin',
                              fontWeight: FontWeight.w900,
                              fontSize: wordFontSize,
                              color: Colors.white,
                              height: 1.0,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Bottom-right "Персоналізований" badge flush to right edge
                  Positioned(
                    right: 0,
                    bottom: h * 0.085,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.036,
                        vertical: h * 0.026,
                      ),
                      decoration: const BoxDecoration(
                        color: _cardBlue,
                        border: Border(
                          top: BorderSide(color: Colors.white, width: 1.5),
                          left: BorderSide(color: Colors.white, width: 1.5),
                          bottom: BorderSide(color: Colors.white, width: 1.5),
                        ),
                      ),
                      child: Text(
                        'Персоналізований',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontFamilyFallback: const [
                            'SF Pro Text',
                            'Helvetica Neue',
                            'Arial',
                            'sans-serif',
                          ],
                          fontWeight: FontWeight.w700,
                          fontSize: badgeFontSize,
                          color: Colors.white,
                          height: 1.05,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onTap,
                          splashColor: Colors.white.withValues(alpha: 0.12),
                          highlightColor: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                  if (showAddButton && onAddTap != null)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: LeocardAddCircleButton(onTap: onAddTap!),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Small circular white `(+)` button overlaid in the top-right corner of the LeoCard.
class LeocardAddCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isOpen;

  const LeocardAddCircleButton({
    super.key,
    required this.onTap,
    this.isOpen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isOpen ? 'Закрити форму' : 'Додати картку',
      child: Material(
        color: AppColors.fieldFill,
        shape: const CircleBorder(
          side: BorderSide(
            color: AppColors.homePrimary,
            width: 1.3,
          ),
        ),
        elevation: 2,
        shadowColor: AppColors.mapShadowLight,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const SizedBox(
            width: 34,
            height: 34,
            child: Center(
              child: CustomPaint(
                size: Size(16, 16),
                painter: _ThinPlusPainter(color: AppColors.homePrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThinPlusPainter extends CustomPainter {
  final Color color;

  const _ThinPlusPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, 1), Offset(cx, size.height - 1), paint);
    canvas.drawLine(Offset(1, cy), Offset(size.width - 1, cy), paint);
  }

  @override
  bool shouldRepaint(covariant _ThinPlusPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LeocardSkylinePainter extends CustomPainter {
  final Color lineColor;

  const _LeocardSkylinePainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = (w * 0.013).clamp(2.4, 5.2);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;

    final fillPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    // 1. Left historic townhouse facade
    final leftWallX = w * 0.165;
    canvas.drawLine(Offset(leftWallX, 0), Offset(leftWallX, h), linePaint);
    canvas.drawLine(Offset(0, h * 0.17), Offset(leftWallX, h * 0.17), linePaint);
    canvas.drawLine(Offset(0, h * 0.46), Offset(leftWallX, h * 0.46), linePaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(leftWallX, h * 0.72), linePaint);

    // Windows in left facade
    for (final yTop in [0.24, 0.53, 0.78]) {
      final yBot = yTop + 0.14;
      canvas.drawLine(
        Offset(w * 0.045, h * yTop),
        Offset(w * 0.045, h * yBot),
        linePaint,
      );
      canvas.drawLine(
        Offset(w * 0.105, h * yTop),
        Offset(w * 0.105, h * yBot),
        linePaint,
      );
    }

    // 2. Center-left vertical pilasters
    for (final xFrac in [0.23, 0.30, 0.36]) {
      canvas.drawLine(
        Offset(w * xFrac, 0),
        Offset(w * xFrac, h * 0.34),
        linePaint,
      );
    }
    canvas.drawLine(
      Offset(w * 0.22, h * 0.72),
      Offset(w * 0.22, h),
      linePaint,
    );

    // 3. Center Lviv City Hall (Ратуша) tower
    canvas.drawRect(
      Rect.fromLTRB(w * 0.395, 0, w * 0.595, h * 0.085),
      fillPaint,
    );
    canvas.drawLine(
      Offset(w * 0.425, h * 0.085),
      Offset(w * 0.425, h),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.565, h * 0.085),
      Offset(w * 0.565, h),
      linePaint,
    );
    // Clock circle on tower
    canvas.drawCircle(
      Offset(w * 0.495, h * 0.24),
      w * 0.036,
      fillPaint,
    );
    canvas.drawLine(
      Offset(w * 0.495, h * 0.68),
      Offset(w * 0.495, h),
      linePaint,
    );

    // 4. Right-center Gothic pointed arches / cathedral spires
    final gothicPeaks = [
      (0.64, 0.08, 0.705),
      (0.705, 0.02, 0.775),
      (0.775, 0.06, 0.84),
    ];
    for (final (leftX, peakY, rightX) in gothicPeaks) {
      final midX = (leftX + rightX) / 2;
      final archPath = Path()
        ..moveTo(w * leftX, h * 0.34)
        ..quadraticBezierTo(w * leftX, h * (peakY + 0.10), w * midX, h * peakY)
        ..quadraticBezierTo(
          w * rightX,
          h * (peakY + 0.10),
          w * rightX,
          h * 0.34,
        );
      canvas.drawPath(archPath, linePaint);
      // Inner lancet rib
      canvas.drawLine(
        Offset(w * midX, h * (peakY + 0.11)),
        Offset(w * midX, h * 0.31),
        linePaint,
      );
    }
    canvas.drawLine(
      Offset(w * 0.74, h * 0.66),
      Offset(w * 0.74, h),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.84, h * 0.66),
      Offset(w * 0.84, h),
      linePaint,
    );

    // 5. Far-right historic tower & arched windows
    final rightPath = Path()
      ..moveTo(w * 0.895, h)
      ..lineTo(w * 0.895, h * 0.25)
      ..quadraticBezierTo(w * 0.945, h * 0.15, w, h * 0.22);
    canvas.drawPath(rightPath, linePaint);

    // Arched window strokes on far right
    for (final winX in [0.935, 0.978]) {
      canvas.drawLine(
        Offset(w * winX, h * 0.50),
        Offset(w * winX, h * 0.64),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LeocardSkylinePainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

class _LeocardTramsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = (w * 0.0165).clamp(3.0, 6.2);
    final radius = w * 0.036;

    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final wheelPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Left carriage bounds
    final lLeft = w * 0.145;
    final lRight = w * 0.485;
    final top = h * 0.315;
    final bottom = h * 0.615;

    // Left carriage outline (with small open gap on lower-right coupling)
    final leftCarriage = Path()
      ..moveTo(lRight, top + radius * 1.15)
      ..arcToPoint(
        Offset(lRight - radius, top),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(lLeft + radius, top)
      ..arcToPoint(
        Offset(lLeft, top + radius),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(lLeft, bottom - radius)
      ..arcToPoint(
        Offset(lLeft + radius, bottom),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(lRight - radius * 0.35, bottom);
    canvas.drawPath(leftCarriage, strokePaint);

    // Right carriage bounds
    final rLeft = w * 0.495;
    final rRight = w * 0.855;

    // Right carriage outline (coupled seamlessly on lower-left, open gap on upper-left)
    final rightCarriage = Path()
      ..moveTo(rLeft + radius * 0.35, top)
      ..lineTo(rRight - radius, top)
      ..arcToPoint(
        Offset(rRight, top + radius),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(rRight, bottom - radius)
      ..arcToPoint(
        Offset(rRight - radius, bottom),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(rLeft + radius, bottom)
      ..arcToPoint(
        Offset(rLeft, bottom - radius * 1.15),
        radius: Radius.circular(radius),
        clockwise: true,
      );
    canvas.drawPath(rightCarriage, strokePaint);

    // Roof pantograph bars above left and right carriages
    final roofY = top - h * 0.052;
    final lMid = (lLeft + lRight) / 2;
    final rMid = (rLeft + rRight) / 2;
    final barHalf = w * 0.048;
    canvas.drawLine(
      Offset(lMid - barHalf, roofY),
      Offset(lMid + barHalf, roofY),
      strokePaint,
    );
    canvas.drawLine(
      Offset(rMid - barHalf, roofY),
      Offset(rMid + barHalf, roofY),
      strokePaint,
    );

    // Wheels underneath left and right carriages
    final wheelR = stroke * 0.95;
    final wheelY = bottom + wheelR * 0.65;
    for (final wx in [
      lLeft + (lRight - lLeft) * 0.23,
      lLeft + (lRight - lLeft) * 0.77,
      rLeft + (rRight - rLeft) * 0.23,
      rLeft + (rRight - rLeft) * 0.77,
    ]) {
      canvas.drawCircle(Offset(wx, wheelY), wheelR, wheelPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
