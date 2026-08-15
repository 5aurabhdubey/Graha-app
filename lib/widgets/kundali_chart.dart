import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/chart_data.dart';

/// Renders a stylized North Indian kundali (square + diagonals + inner
/// diamond = 12 houses), with planet placements as glowing, gently
/// twinkling points. Purely decorative geometry — the real house/planet
/// math should come from your astrology API (see services/astrology_service.dart).
class KundaliChart extends StatefulWidget {
  final List<PlanetPlacement> planets;
  final double size;

  const KundaliChart({super.key, required this.planets, this.size = 320});

  @override
  State<KundaliChart> createState() => _KundaliChartState();
}

class _KundaliChartState extends State<KundaliChart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _KundaliPainter(
            planets: widget.planets,
            t: _controller.value,
          ),
        );
      },
    );
  }
}

class _KundaliPainter extends CustomPainter {
  final List<PlanetPlacement> planets;
  final double t; // 0..1 animation phase, drives twinkle

  _KundaliPainter({required this.planets, required this.t});

  // Approximate centroid positions for houses 1–12 on a 0..1 normalized box,
  // arranged in the classic rotationally-symmetric North Indian layout.
  static const List<Offset> houseCenters = [
    Offset(0.5, 0.2875),  // 1
    Offset(0.2143, 0.15), // 2
    Offset(0.15, 0.2143), // 3
    Offset(0.1964, 0.5),  // 4
    Offset(0.15, 0.7857), // 5
    Offset(0.2143, 0.85), // 6
    Offset(0.5, 0.7125),  // 7
    Offset(0.7857, 0.85), // 8
    Offset(0.85, 0.7857), // 9
    Offset(0.8036, 0.5),  // 10
    Offset(0.85, 0.2143), // 11
    Offset(0.7857, 0.15), // 12
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(size.width * 0.15, size.height * 0.15, size.width * 0.7, size.height * 0.7);

    final gridPaint = Paint()
      ..color = AppColors.ivory.withOpacity(0.28)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    // Outer square
    canvas.drawRect(box, gridPaint);

    // Diagonals
    canvas.drawLine(box.topLeft, box.bottomRight, gridPaint);
    canvas.drawLine(box.topRight, box.bottomLeft, gridPaint);

    // Inner diamond (midpoints of each side)
    final topMid = Offset(box.center.dx, box.top);
    final rightMid = Offset(box.right, box.center.dy);
    final bottomMid = Offset(box.center.dx, box.bottom);
    final leftMid = Offset(box.left, box.center.dy);
    final diamond = Path()
      ..moveTo(topMid.dx, topMid.dy)
      ..lineTo(rightMid.dx, rightMid.dy)
      ..lineTo(bottomMid.dx, bottomMid.dy)
      ..lineTo(leftMid.dx, leftMid.dy)
      ..close();
    canvas.drawPath(diamond, gridPaint);

    // House numbers
    for (int i = 0; i < 12; i++) {
      final rel = houseCenters[i];
      final pos = Offset(box.left + rel.dx * box.width, box.top + rel.dy * box.height);
      _drawText(canvas, '${i + 1}', pos, AppColors.ivory.withOpacity(0.35), 10);
    }

    // Aspect lines between occupied houses (subtle, decorative)
    final aspectPaint = Paint()
      ..color = AppColors.lavender.withOpacity(0.28)
      ..strokeWidth = 0.7;
    for (int i = 0; i < planets.length - 1; i++) {
      final a = _planetPos(box, planets[i].house);
      final b = _planetPos(box, planets[i + 1].house);
      canvas.drawLine(a, b, aspectPaint);
    }

    // Planets — glowing, twinkling
    for (int i = 0; i < planets.length; i++) {
      final p = planets[i];
      final pos = _planetPos(box, p.house);
      final phase = (t * 2 * pi) + (i * 1.3);
      final twinkle = 0.55 + 0.45 * ((sin(phase) + 1) / 2);

      final glow = Paint()
        ..color = p.color.withOpacity(0.35 * twinkle)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(pos, 9, glow);

      final dot = Paint()..color = p.color.withOpacity(twinkle);
      canvas.drawCircle(pos, 4.5, dot);

      _drawText(canvas, p.symbol, pos + const Offset(10, -4), p.color.withOpacity(twinkle), 12, bold: true);
    }
  }

  Offset _planetPos(Rect box, int house) {
    // Nudge planets slightly off the house-number label so they don't overlap.
    final rel = houseCenters[(house - 1).clamp(0, 11)];
    return Offset(box.left + rel.dx * box.width - 4, box.top + rel.dy * box.height - 10);
  }

  void _drawText(Canvas canvas, String text, Offset pos, Color color, double fontSize, {bool bold = false}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, pos - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _KundaliPainter oldDelegate) => oldDelegate.t != t;
}
