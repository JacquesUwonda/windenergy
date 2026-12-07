import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

class OrientationCard extends StatelessWidget {
  final double? wind;
  final double orientationDeg;
  const OrientationCard({super.key, this.wind, required this.orientationDeg});

  String _compassLabel(double deg) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return labels[((deg % 360) / 45).round() % 8];
  }

  @override
  Widget build(BuildContext context) {
    final gap = wind == null ? null : (((orientationDeg - wind! + 540) % 360) - 180).abs();
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Wind turbine orientation', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              Semantics(
                label: 'Compass: wind turbine oriented at ${orientationDeg.round()} degrees, ${_compassLabel(orientationDeg)}',
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(painter: _CompassPainter(turbineDeg: orientationDeg, windDeg: wind)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Turbine', style: TextStyle(fontSize: 12, color: DefaultColors.muted)),
                    Text(
                      '${orientationDeg.round()}° ${_compassLabel(orientationDeg)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                    if (wind != null) ...[
                      const SizedBox(height: 10),
                      const Text('Wind direction', style: TextStyle(fontSize: 12, color: DefaultColors.muted)),
                      Text(
                        '${wind!.round()}° ${_compassLabel(wind!)}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DefaultColors.warning),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gap : ${gap!.round()}°, ${gap <= 15 ? 'well-aligned' : 'to keep an eye on'}',
                        style: const TextStyle(fontSize: 12, color: DefaultColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({required this.turbineDeg, this.windDeg});
  final double turbineDeg;
  final double? windDeg;

  double _rad(double deg) => deg * pi / 180;

  void _label(Canvas canvas, String text, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DefaultColors.muted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;

    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = DefaultColors.divider;
    canvas.drawCircle(c, r, ring..strokeWidth = 2);
    canvas.drawCircle(c, r * 0.7, ring..strokeWidth = 1);

    const cardinals = {'N': 0.0, 'E': 90.0, 'S': 180.0, 'O': 270.0};
    cardinals.forEach((label, deg) {
      final a = _rad(deg);
      _label(canvas, label, c + Offset(sin(a), -cos(a)) * (r - 12));
    });

    if (windDeg != null) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(_rad(windDeg!));
      final dash = Paint()
        ..color = DefaultColors.warning
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (double y = 0; y < r * 0.5; y += 8) {
        canvas.drawLine(Offset(0, -y), Offset(0, -(y + 4)), dash);
      }
      canvas.restore();
    }

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_rad(turbineDeg));
    final arrow = Paint()
      ..color = DefaultColors.accent
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(0, -r * 0.55), arrow);
    final head = Path()
      ..moveTo(0, -r * 0.8)
      ..lineTo(-9, -r * 0.55)
      ..lineTo(9, -r * 0.55)
      ..close();
    canvas.drawPath(head, Paint()..color = DefaultColors.accent);
    canvas.restore();

    canvas.drawCircle(c, 6, Paint()..color = DefaultColors.accent);
    canvas.drawCircle(
      c,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.turbineDeg != turbineDeg || old.windDeg != windDeg;
}