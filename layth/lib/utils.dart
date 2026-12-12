const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// يحوّل الأرقام اللاتينية إلى أرقام عربية-هندية (٠١٢٣...)
String toAr(Object? value) {
  final s = value?.toString() ?? '';
  final buf = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    buf.write(d == null ? ch : _arabicDigits[d]);
  }
  return buf.toString();
}

/// صيغة الوقت:mm:ss (أو h:mm:ss) بأرقام عربية
String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final text = d.inHours > 0
      ? '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}'
      : '${two(d.inMinutes)}:${two(d.inSeconds)}';
  return toAr(text);
}
