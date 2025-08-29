import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String formatChatTimestamp(DateTime? dt, {Locale? locale}) {
  if (dt == null) return '';
  final local = dt.toLocal();
  final now = DateTime.now();

  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  final hm = DateFormat.Hm(locale?.toLanguageTag()); // 24h (locale-aware)

  if (sameDay(local, today)) {
    return hm.format(local); // ex: 14:07
  }
  if (sameDay(local, yesterday)) {
    return 'Kemarin ${hm.format(local)}';
  }
  if (local.year == now.year) {
    return DateFormat('dd MMM HH:mm', locale?.toLanguageTag()).format(local); // 29 Agu 14:07
  }
  return DateFormat('dd/MM/yy HH:mm', locale?.toLanguageTag()).format(local);
}
