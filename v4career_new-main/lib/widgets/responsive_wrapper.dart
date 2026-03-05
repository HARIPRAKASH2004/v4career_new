import 'package:flutter/material.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.maxWidth = 600, // Standard max width for forms/content on desktop
  });

  @override
  Widget build(BuildContext context) {
    // Returning child directly to allow "Full View" as requested. 
    // The LayoutBuilder or MediaQuery can still be used inside screens for specific desktop adaptations.
    return child;
  }

}
