/// One rounding rule for every attribute number the user sees (tiles, Breakdown, level-up).
int displayAttr(double v) => v.round();

/// 18420 -> "18,420"
String formatInt(num v) {
  final s = v.round().abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String signed(num v) => v >= 0 ? '+${formatInt(v)}' : formatInt(v);

String formatDuration(double minutes) {
  final m = minutes.round();
  if (m < 60) return '$m min';
  final h = m ~/ 60;
  final r = m % 60;
  return r == 0 ? '${h}h' : '${h}h ${r}m';
}

String twoDigits(int n) => n.toString().padLeft(2, '0');

String formatClock(DateTime t) => '${twoDigits(t.hour)}:${twoDigits(t.minute)}';

/// "just now", "4 min ago", "3 h ago", "2 d ago".
String ago(DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  return '${d.inDays} d ago';
}

String formatDate(DateTime d) {
  const mo = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${mo[d.month - 1]}';
}
