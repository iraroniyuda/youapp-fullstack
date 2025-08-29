import 'dart:ui';

import 'package:flutter/material.dart';

class FrostedCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double sigma;           
  final double overlayOpacity;
  final Color borderColor;

  const FrostedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
    this.radius = 16,
    this.sigma = 12,
    this.overlayOpacity = 0.12,
    this.borderColor = const Color(0x22FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    final r = Radius.circular(radius);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.all(r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(overlayOpacity),
              borderRadius: BorderRadius.all(r),
              border: Border.all(color: borderColor),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.all(r),
                onTap: onTap,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
