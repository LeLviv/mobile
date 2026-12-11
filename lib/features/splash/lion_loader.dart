import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Екран завантаження: лев вибігає з далечі, присідає й стрибає на користувача.
///
/// Малюється в "дизайн-розмірі" 412x916 і масштабується під будь-який екран
/// (за шириною). Цикл триває [LionLoader.cycle] (4,6 с) і повторюється.
class LionLoader extends StatefulWidget {
  const LionLoader({
    super.key,
    this.backgroundColor = const Color(0xFF7D1315),
    this.assetPath = 'assets/images/lion.png',
    this.showProgress = true,
    this.onCycleComplete,
  });

  /// Колір фону (за замовчуванням червоний із твого макета).
  final Color backgroundColor;

  /// Шлях до картинки лева в assets.
  final String assetPath;

  /// Показувати смужку прогресу внизу.
  final bool showProgress;

  /// Викликається після завершення одного повного циклу анімації.
  final VoidCallback? onCycleComplete;

  static const Duration cycle = Duration(milliseconds: 4600);

  @override
  State<LionLoader> createState() => _LionLoaderState();
}

class _LionLoaderState extends State<LionLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: LionLoader.cycle)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onCycleComplete?.call();
          _controller.forward(from: 0);
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: widget.backgroundColor,
      child: LayoutBuilder(
        builder: (context, box) {
          final k = box.maxWidth / _LionFrame.designW; // масштаб за шириною
          final screenH = box.maxHeight;
          return ClipRect(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final f = _LionFrame.at(
                    _controller.value * _LionFrame.cycleSeconds,
                  );
                  return _buildScene(f, k, box.maxWidth, screenH);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScene(_LionFrame f, double k, double w, double screenH) {
    const lionW = _LionFrame.lionW;
    const lionH = _LionFrame.lionH;

    // Вертикальні позиції беремо пропорційно до висоти реального екрана.
    final py = f.by * screenH / _LionFrame.designH;
    final px =
        w / 2 + (f.shake == 0 ? 0 : math.sin(f.u * 90) * 6 * f.shake * k);

    final m = Matrix4.identity()
      ..translateByDouble(px, py, 0.0, 1.0)
      ..rotateZ(f.rot * math.pi / 180)
      ..scaleByDouble(f.s * k * f.sx, f.s * k * f.sy, 1.0, 1.0)
      ..translateByDouble(-lionW / 2, -lionH * 1.02, 0.0, 1.0);

    // Тінь під левом.
    final shw = lionW * 0.8 * f.s * k * (1 - 0.35 * f.air);
    final shh = 26 * f.s * k * (1 - 0.3 * f.air);
    final shadowOpacity = f.u < _LionFrame.leapEnd
        ? _LionFrame._c(f.op * (0.85 - 0.5 * f.air))
        : 0.0;
    final shadowTop = py + (f.u < _LionFrame.crouchEnd ? -6 * f.s * k : 0.0);

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // тінь
        Positioned(
          left: w / 2 - shw / 2,
          top: shadowTop,
          width: shw,
          height: shh,
          child: Opacity(
            opacity: shadowOpacity,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: const ClipOval(
                child: ColoredBox(color: Color.fromRGBO(40, 0, 2, 0.55)),
              ),
            ),
          ),
        ),
        // лев: лапи (малюються кодом) + голова (картинка)
        Positioned(
          left: 0,
          top: 0,
          width: lionW,
          height: lionH,
          child: Opacity(
            opacity: _LionFrame._c(f.op),
            child: Transform(
              transform: m,
              child: SizedBox(
                width: lionW,
                height: lionH,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _LegsPainter(f)),
                    ),
                    Positioned.fill(
                      child: Image.asset(
                        widget.assetPath,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // спалах при стрибку
        if (f.flash > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: Color.fromRGBO(249, 176, 102, _LionFrame._c(f.flash)),
              ),
            ),
          ),
        // смужка прогресу
        if (widget.showProgress)
          Positioned(
            left: 0,
            right: 0,
            bottom: screenH * 0.06,
            child: Center(
              child: SizedBox(
                width: 120 * k,
                height: 5 * k,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3 * k),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Color.fromRGBO(255, 243, 226, 0.18),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 120 * k * f.progress,
                        child: const ColoredBox(color: Color(0xFFF9B066)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Усі параметри анімації для моменту часу [u] (секунди в межах циклу).
class _LionFrame {
  _LionFrame({
    required this.u,
    required this.s,
    required this.sx,
    required this.sy,
    required this.by,
    required this.rot,
    required this.op,
    required this.air,
    required this.shake,
    required this.flash,
    required this.ph,
    required this.ext,
    required this.claw,
    required this.progress,
  });

  // дизайн-розміри
  static const double designW = 412;
  static const double designH = 916;
  static const double lionW = 330; // ширина лева в дизайн-пікселях
  static const double lionH = lionW * 562 / 640;

  // таймінг, секунди
  static const double cycleSeconds = 4.6;
  static const double runEnd = 3.1; // біг
  static const double crouchEnd = 3.5; // присідання
  static const double leapEnd = 4.15; // стрибок

  final double u,
      s,
      sx,
      sy,
      by,
      rot,
      op,
      air,
      shake,
      flash,
      ext,
      claw,
      progress;
  final double? ph; // фаза бігу (null = стоїть)

  static double _c(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);
  static double _eo3(double x) => 1 - math.pow(1 - x, 3).toDouble();
  static double _ei3(double x) => x * x * x;

  factory _LionFrame.at(double t) {
    final u = t % cycleSeconds;
    const h = designH;
    double sx = 1, sy = 1, s, by, rot = 0, op = 1, air = 0, shake = 0;
    double flash = 0, ext = 0, claw = 0;
    double? ph;

    if (u < runEnd) {
      final p = u / runEnd;
      final q = math.pow(p, 2.1).toDouble();
      s = 0.06 + 0.84 * q;
      by = h * 0.40 + h * 0.30 * q;
      ph = (10 * math.pow(p, 1.25).toDouble()) * math.pi;
      final hop = math.sin(ph).abs();
      air = hop;
      by -= hop * 46 * s * 1.1;
      rot = math.sin(ph) * 5;
      sy = 1 - 0.05 * (1 - hop) + 0.03 * hop;
      sx = 1 - 0.03 * hop;
      op = _c(u / 0.35);
    } else if (u < crouchEnd) {
      final c = (u - runEnd) / (crouchEnd - runEnd);
      final e = math.sin(c * math.pi / 2);
      s = 0.90;
      by = h * 0.70 + 4 * e;
      sy = 1 - 0.16 * e;
      sx = 1 + 0.08 * e;
      rot = -2 * e;
      ext = -0.14 * e;
    } else if (u < leapEnd) {
      final l = (u - crouchEnd) / (leapEnd - crouchEnd);
      s = 0.90 + 3.6 * _ei3(l);
      by = h * 0.70 - (h * 0.05) * _eo3(l) + h * 0.30 * _ei3(l);
      air = 1 - l;
      sy = 1.10 - 0.10 * l;
      sx = 1 - 0.06 * l;
      rot = -2 - 6 * l;
      flash = _c((l - 0.8) / 0.2) * 0.55;
      ext = _eo3(_c(l * 1.6));
      claw = ext;
      if (l > 0.85) shake = (l - 0.85) / 0.15;
    } else {
      final f = (u - leapEnd) / (cycleSeconds - leapEnd);
      s = 4.5 + 0.4 * f;
      by = h * 0.98;
      rot = -8;
      op = 1 - _c(f / 0.8);
      flash = 0.55 * (1 - _c(f / 0.5));
      shake = 1 - f;
      ext = 1;
      claw = 1;
    }

    return _LionFrame(
      u: u,
      s: s,
      sx: sx,
      sy: sy,
      by: by,
      rot: rot,
      op: op,
      air: air,
      shake: shake,
      flash: flash,
      ph: ph,
      ext: ext,
      claw: claw,
      progress: _c(u / leapEnd),
    );
  }
}

class _Leg {
  const _Leg(this.x, this.y, this.side, this.off, this.back);
  final double x, y; // "стегно" у координатах малюнка лева 640x562
  final int side; // -1 ліва, +1 права
  final double off; // зсув фази (діагональна хода)
  final bool back; // задня лапа
}

class _LegsPainter extends CustomPainter {
  _LegsPainter(this.f);
  final _LionFrame f;

  // Порядок малювання: спершу задні, потім передні. Усі лапи лежать ПІД головою,
  // тому з-під гриви видно лише ноги й лапи.
  static const _legs = <_Leg>[
    _Leg(196, 452, -1, math.pi, true),
    _Leg(444, 452, 1, 0, true),
    _Leg(256, 446, -1, 0, false),
    _Leg(384, 446, 1, math.pi, false),
  ];

  static const _stroke = Color(0xFFD63F1F);
  static const _ink = Color(0xFF2A1208);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 640, size.height / 562);
    for (final g in _legs) {
      _paintLeg(canvas, g);
    }
    canvas.restore();
  }

  void _paintLeg(Canvas canvas, _Leg g) {
    final tt = f.ph == null ? 0.0 : math.sin(f.ph! + g.off);
    final s =
        (g.back ? 0.92 : 1.0) +
        (g.back ? 0.12 : 0.22) * tt +
        f.ext * (g.back ? 0.25 : 0.8);
    final ty = (g.back ? 8 : 16) * tt + f.ext * (g.back ? 10 : 30);
    final extPos = f.ext > 0 ? f.ext : 0.0;
    final a =
        -g.side * ((g.back ? 10 : 4) + extPos * (g.back ? 20 : 26) + 6 * tt);
    final claw = _LionFrame._c(f.claw * (g.back ? 0.6 : 1.0));

    final legFill = g.back ? const Color(0xFFF2A25A) : const Color(0xFFF9B066);
    final pawFill = legFill;

    canvas.save();
    canvas.translate(g.x, g.y + ty);
    canvas.rotate(a * math.pi / 180);
    canvas.scale(s, s);

    final fill = Paint()..style = PaintingStyle.fill;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = _stroke;

    // нога
    final leg = Path()
      ..moveTo(-30, -20)
      ..quadraticBezierTo(-40, 70, -42, 142)
      ..lineTo(42, 142)
      ..quadraticBezierTo(40, 70, 30, -20)
      ..close();
    canvas.drawPath(leg, fill..color = legFill);
    canvas.drawPath(leg, line);

    // кігті (з'являються під час стрибка)
    if (claw > 0.01) {
      final cf = Paint()
        ..style = PaintingStyle.fill
        ..color = Color.fromRGBO(255, 243, 226, claw);
      final cs = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Color.fromRGBO(214, 63, 31, claw);
      for (final c in const [
        [-24.0, 168.0, -16.0, 196.0, -8.0, 168.0],
        [-8.0, 172.0, 0.0, 202.0, 8.0, 172.0],
        [8.0, 168.0, 16.0, 196.0, 24.0, 168.0],
      ]) {
        final p = Path()
          ..moveTo(c[0], c[1])
          ..lineTo(c[2], c[3])
          ..lineTo(c[4], c[5])
          ..close();
        canvas.drawPath(p, cf);
        canvas.drawPath(p, cs);
      }
    }

    // лапа
    final paw = Rect.fromCenter(
      center: const Offset(0, 150),
      width: 92,
      height: 58,
    );
    canvas.drawOval(paw, fill..color = pawFill);
    canvas.drawOval(paw, line);
    // подушечка
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 158), width: 40, height: 24),
      fill..color = const Color(0xFFF58847),
    );
    // пальці
    final toes = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = _ink;
    canvas.drawLine(const Offset(-18, 138), const Offset(-18, 160), toes);
    canvas.drawLine(const Offset(0, 136), const Offset(0, 164), toes);
    canvas.drawLine(const Offset(18, 138), const Offset(18, 160), toes);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LegsPainter old) => old.f.u != f.u;
}
