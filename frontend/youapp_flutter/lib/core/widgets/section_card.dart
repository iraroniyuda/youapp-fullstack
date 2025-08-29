import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionCard extends StatelessWidget {

  final String? title;

  final Widget child;

  final Widget? trailing;

  final Widget? leading;

  final EdgeInsetsGeometry headerPadding;

  final EdgeInsetsGeometry contentPadding;

  final double headerContentGap;

  final TextStyle? titleStyle;

  final Color? backgroundColor;

  final Color? borderColor;

  final double borderRadius;

  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.trailing,
    this.leading,
    this.headerPadding = const EdgeInsets.fromLTRB(16, 8, 8, 0),
    this.contentPadding = const EdgeInsets.fromLTRB(16, 8, 16, 16),
    this.headerContentGap = 4,
    this.titleStyle,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final hasHeader = title != null || leading != null || trailing != null;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? const Color(0xFF30363D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasHeader) ...[
            Padding(
              padding: headerPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: leading!,
                    ),
                  ],
                  if (title != null)
                    Expanded(
                      child: Text(
                        title!,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle ??
                            const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            SizedBox(height: headerContentGap),
          ],
          Padding(
            padding: contentPadding,
            child: child,
          ),
        ],
      ),
    );
  }
}
