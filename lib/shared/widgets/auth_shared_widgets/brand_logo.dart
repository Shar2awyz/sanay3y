import 'package:flutter/material.dart';

/// A custom-drawn vector logo for the SANY3Y brand.
///
/// Draws a house/roof shape with a professional worker silhouette inside,
/// scaling dynamically to fit any container.
class BrandLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const BrandLogo({
    super.key,
    this.size = 120.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? const Color(0xFFF59E0B); // Gold/Amber brand color

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoPainter(color: logoColor),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;

  _LogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Roof triangular path
    final Path roofPath = Path();
    roofPath.moveTo(size.width * 0.5, size.height * 0.1);
    roofPath.lineTo(size.width * 0.9, size.height * 0.45);
    roofPath.moveTo(size.width * 0.5, size.height * 0.1);
    roofPath.lineTo(size.width * 0.1, size.height * 0.45);
    canvas.drawPath(roofPath, linePaint);

    // House walls path
    final Path wallsPath = Path();
    wallsPath.moveTo(size.width * 0.22, size.height * 0.45);
    wallsPath.lineTo(size.width * 0.22, size.height * 0.85);
    wallsPath.lineTo(size.width * 0.78, size.height * 0.85);
    wallsPath.lineTo(size.width * 0.78, size.height * 0.45);
    canvas.drawPath(wallsPath, linePaint);

    // Person head inside the house
    final double headRadius = size.width * 0.1;
    final Offset headCenter = Offset(size.width * 0.5, size.height * 0.48);
    canvas.drawCircle(headCenter, headRadius, fillPaint);

    // Person body/shoulders inside the house
    final Rect bodyRect = Rect.fromLTWH(
      size.width * 0.35,
      size.height * 0.62,
      size.width * 0.3,
      size.height * 0.2,
    );
    final RRect bodyRRect = RRect.fromRectAndCorners(
      bodyRect,
      topLeft: Radius.circular(size.width * 0.06),
      topRight: Radius.circular(size.width * 0.06),
    );
    canvas.drawRRect(bodyRRect, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
