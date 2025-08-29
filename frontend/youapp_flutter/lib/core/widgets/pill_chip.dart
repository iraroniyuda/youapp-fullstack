import 'package:flutter/material.dart';

class PillChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;

  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;

  const PillChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle? base =
        Theme.of(context).chipTheme.labelStyle ?? DefaultTextStyle.of(context).style;
    final TextStyle? effectiveStyle =
        (textColor != null) ? base?.copyWith(color: textColor) : null;

    return Chip(
      label: Text(label, style: effectiveStyle),
      padding: padding,                          
      backgroundColor: backgroundColor,          
      shape: (borderColor != null)
          ? StadiumBorder(side: BorderSide(color: borderColor!))
          : null,                                
      deleteIcon: onDeleted != null ? const Icon(Icons.close, size: 16) : null,
      onDeleted: onDeleted,
    );
  }
}
