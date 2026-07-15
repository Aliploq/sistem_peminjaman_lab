import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Bungkus setiap Scaffold body dengan widget ini supaya
/// background gradient teal->hijau konsisten di semua halaman.
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.backgroundGradient,
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
