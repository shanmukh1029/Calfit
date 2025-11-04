import 'package:flutter/material.dart';
import 'package:calfit/core/app_colors.dart';

class StaticBackground extends StatelessWidget {
  final Widget child;
  
  const StaticBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.getBackground(context),
      child: child,
    );
  }
}