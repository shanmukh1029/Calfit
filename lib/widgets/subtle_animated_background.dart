import 'package:flutter/material.dart';

class SubtleAnimatedBackground extends StatelessWidget {
  final Widget child;
  
  const SubtleAnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Simple solid dark background - no gradients, no animations
    return Container(
      color: const Color(0xFF0A0A0A),
      child: child,
    );
  }
}