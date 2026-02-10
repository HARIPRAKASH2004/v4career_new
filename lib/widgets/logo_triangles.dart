import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LogoTriangles extends StatelessWidget {
  final double size;
  const LogoTriangles({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 40,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 5,
            child: Transform.rotate(
              angle: 0.5,
              child: Triangle(color: const Color(0xFF42B7E2), size: size),
            ),
          ),
          Positioned(
            left: 30,
            top: 0,
            child: Transform.rotate(
              angle: -0.2,
              child: Triangle(color: const Color(0xFFE57E25), size: size),
            ),
          ),
          Positioned(
            left: 45,
            top: 15,
            child: Transform.rotate(
              angle: 0.3,
              child: Triangle(color: const Color(0xFF86BC25), size: size),
            ),
          ),
        ],
      ),
    );
  }
}

class Triangle extends StatelessWidget {
  final Color color;
  final double size;
  const Triangle({super.key, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: TrianglePainter(color: color),
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()..color = color;
    var path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class V4Logo extends StatelessWidget {
  const V4Logo({super.key});

  @override
  Widget build(BuildContext context) {
    const Color logoBrown = Color(0xFFB1704B);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LogoTriangles(),
                const SizedBox(height: 5),
                Text(
                  "v4career",
                  style: GoogleFonts.outfit(
                    color: logoBrown,
                    fontSize: 42,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 65),
          child: Text(
            "Go-to person",
            style: GoogleFonts.outfit(
              color: logoBrown,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}
