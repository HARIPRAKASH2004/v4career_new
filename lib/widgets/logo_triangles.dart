import 'package:flutter/material.dart';

class V4Logo extends StatelessWidget {
  const V4Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      height: 120, // Adjusted for the header
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.error_outline, size: 50, color: Colors.red);
      },
    );
  }
}
