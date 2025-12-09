import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final List<Color> colors;
  final Widget child;

  /// Optional background image asset (e.g. "assets/images/bg_sunny.png")
  final String? imageAsset;

  const GradientBackground({
    super.key,
    required this.colors,
    required this.child,
    this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (imageAsset != null)
          Positioned.fill(
            child: Image.asset(
              imageAsset!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: colors.first);
              },
            ),
          )
        else
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
        Positioned.fill(child: child),
      ],
    );
  }
}
