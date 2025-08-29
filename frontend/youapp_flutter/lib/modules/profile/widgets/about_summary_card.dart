import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/profile.dart';

class AboutSummaryCard extends StatelessWidget {
  final Profile p;
  final VoidCallback onEdit;
  const AboutSummaryCard({super.key, required this.p, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    String birthdayText = '-';
    if (p.birthday != null) {
      final b = p.birthday!;
      final now = DateTime.now();
      int age = now.year - b.year - ((now.month < b.month || (now.month == b.month && now.day < b.day)) ? 1 : 0);
      birthdayText = '${b.day.toString().padLeft(2, '0')} / ${b.month.toString().padLeft(2, '0')} / ${b.year} (Age $age)';
    }

    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(k, style: const TextStyle(color: AppTheme.subtext))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Text('About', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              IconButton(onPressed: onEdit, icon: const Icon(Icons.edit, size: 18)),
            ],
          ),
          const SizedBox(height: 6),
          row('Birthday:', birthdayText),
          row('Horoscope:', p.horoscope ?? '-'),
          row('Zodiac:', p.zodiac ?? '-'),
          row('Height:', p.heightCm != null ? '${p.heightCm} cm' : '-'),
          row('Weight:', p.weightKg != null ? '${p.weightKg} kg' : '-'),
        ],
      ),
    );
  }
}
