import 'package:flutter/material.dart';

class V4Logo extends StatelessWidget {
  final double height;
  final CrossAxisAlignment crossAxisAlignment;
  const V4Logo({super.key, this.height = 100, this.crossAxisAlignment = CrossAxisAlignment.start});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Image.asset(
          'assets/logo.png',
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.error_outline, size: height * 0.5, color: Colors.red);
          },
        ),
      ],
    );
  }
}

class LogoTriangles extends StatelessWidget {
  final double size;
  const LogoTriangles({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Orange Triangle (Top Right)
          Positioned(
            top: size * 0.05,
            right: size * 0.05,
            child: CustomPaint(
              size: Size(size * 0.3, size * 0.3),
              painter: TrianglePainter(const Color(0xFFF17326)),
            ),
          ),
          // Blue Triangle (Left)
          Positioned(
            top: size * 0.3,
            left: size * 0.05,
            child: CustomPaint(
              size: Size(size * 0.3, size * 0.3),
              painter: TrianglePainter(const Color(0xFF42B7E2)),
            ),
          ),
          // Green Triangle (Bottom Right)
          Positioned(
            bottom: size * 0.05,
            right: size * 0.15,
            child: CustomPaint(
              size: Size(size * 0.3, size * 0.3),
              painter: TrianglePainter(const Color(0xFF7CC544)),
            ),
          ),
        ],
      ),
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
