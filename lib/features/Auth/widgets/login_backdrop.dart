import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../login_visuals.dart';

/// Las curvas se trazan sobre las coordenadas de la referencia, sin rasterizarla.
class LoginBackdrop extends StatelessWidget {
  const LoginBackdrop({super.key, required this.visuals});
  final LoginVisuals visuals;
  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(visuals)));
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.v);
  final LoginVisuals v;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = v.background);
    final scale = math.min(size.width / 1724, size.height / 912);
    canvas.save();
    canvas.translate(
      (size.width - 1724 * scale) / 2,
      (size.height - 912 * scale) / 2,
    );
    canvas.scale(scale);
    const rect = Rect.fromLTWH(-1000, -1000, 3724, 2912);
    final upper = Path()
      ..moveTo(-1000, 70)
      ..lineTo(1780, -160)
      ..cubicTo(1590, 110, 1500, 150, 1230, 240)
      ..cubicTo(740, 380, 510, 500, -100, 670)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: v.dark
              ? const [Color(0xFF35312C), Color(0xFF101010)]
              : const [Color(0xFFE4DACE), Color(0xFFF9F6F1)],
        ).createShader(const Rect.fromLTWH(0, 0, 1724, 912)),
    );

    final lower = Path()
      ..moveTo(-100, 330)
      ..cubicTo(290, 430, 270, 700, 780, 775)
      ..lineTo(910, 1000)
      ..lineTo(-100, 1000)
      ..close();
    canvas.drawPath(
      lower,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: v.dark
              ? const [Color(0xFF302C27), Color(0xFF0A0A0A)]
              : const [Color(0xFFE9DFD2), Color(0xFFF8F5F0)],
        ).createShader(const Rect.fromLTWH(0, 350, 900, 560)),
    );

    final curve = Path()
      ..moveTo(1072, 0)
      ..cubicTo(930, 124, 861, 248, 833, 426)
      ..cubicTo(820, 513, 979, 690, 687, 912);
    // Halo ancho, resplandor interior y núcleo fino de la división dorada.
    for (final (sigma, width, alpha) in [
      (48.0, 26.0, .27),
      (18.0, 10.0, .35),
      (5.0, 3.0, .5),
    ]) {
      canvas.drawPath(
        curve,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = v.gold.withValues(alpha: alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
      );
    }
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.gold,
            v.dark ? const Color(0xFFFFE5BF) : v.gold,
            v.gold.withValues(alpha: .18),
            v.gold,
            v.dark ? const Color(0xFFFFE3BD) : v.gold,
          ],
          stops: const [0, .25, .52, .73, 1],
        ).createShader(const Rect.fromLTWH(680, 0, 400, 912)),
    );
    // Luz ambiental en los extremos, sin cubrir el formulario.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            v.gold.withValues(alpha: v.dark ? .10 : .08),
            v.gold.withValues(alpha: 0),
          ],
        ).createShader(const Rect.fromLTWH(1180, 620, 1000, 740)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.v.brightness != v.brightness;
}
