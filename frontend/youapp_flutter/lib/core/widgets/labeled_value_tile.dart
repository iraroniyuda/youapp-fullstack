
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LabeledValueTile extends StatelessWidget {
  final String label;
  final String value;
  const LabeledValueTile({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: AppTheme.subtext)),
          ),
          Expanded(child: Text(value.isEmpty ? '-' : value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
