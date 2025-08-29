
DateTime? parseServerTime(dynamic v) {
  if (v == null) return null;

  if (v is int) {
    final isSeconds = v <= 2147483647;
    final ms = isSeconds ? v * 1000 : v;
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
  }

  if (v is String && v.isNotEmpty) {
    final dt = DateTime.tryParse(v);
    if (dt != null) return dt.toLocal();
  }
  return null;
}
