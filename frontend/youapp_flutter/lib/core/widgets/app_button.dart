import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final Gradient? gradient;
  final double height;
  final double radius;


  final bool glow;
  final double glowOpacity;
  final double glowOffset;
  final double glowHeight;
  final double glowBlur;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
    this.gradient,
    this.height = 48,
    this.radius = 12,
    this.glow = true,
    this.glowOpacity = 0.35,
    this.glowOffset = 24,
    this.glowHeight = 44,
    this.glowBlur = 28,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final g = gradient ?? AppTheme.primaryCta;

    Color startColor() =>
        g is LinearGradient ? g.colors.first : const Color(0xFF62CDCB);
    Color endColor() =>
        g is LinearGradient ? g.colors.last : const Color(0xFF4599DB);

    return Container(
      margin: EdgeInsets.only(bottom: enabled && glow ? glowOffset : 0),
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (enabled && glow)
            Positioned(
              left: 8,
              right: 8,
              bottom: -glowOffset,
              child: IgnorePointer(
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: glowBlur,
                    sigmaY: glowBlur,
                  ),
                  child: Container(
                    height: glowHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius * 1.8),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          startColor().withOpacity(glowOpacity),
                          endColor().withOpacity(glowOpacity),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: enabled ? onPressed : null,
                splashColor: Colors.white.withOpacity(0.12),
                highlightColor: Colors.white.withOpacity(0.05),
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    gradient: g,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (!enabled)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(radius),
                            color: Colors.black.withOpacity(0.45),
                          ),
                        ),

                      Center(
                        child: loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
