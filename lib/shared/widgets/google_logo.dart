import 'package:flutter/material.dart';

class GoogleLogoWidget extends StatelessWidget {
  final double size;

  const GoogleLogoWidget({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double center = w / 2;
    final double radius = w / 2;
    final double strokeWidth = w * 0.22;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(
      center: Offset(center, center),
      radius: radius - strokeWidth / 2,
    );

    // Red arc (Top left / top right)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -0.7, 2.2, false, paint);

    // Yellow arc (Bottom left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 1.5, 1.3, false, paint);

    // Green arc (Bottom right)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 2.8, 1.1, false, paint);

    // Blue arc & horizontal bar (Middle right)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, 3.9, 1.7, false, paint);

    // Horizontal bar for 'G'
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final barRect = Rect.fromLTWH(
      center - strokeWidth * 0.2,
      center - strokeWidth / 2,
      radius + strokeWidth * 0.2,
      strokeWidth,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
