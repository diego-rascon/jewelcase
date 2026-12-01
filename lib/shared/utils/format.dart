/// "3:07", or "1:02:45" from an hour on.
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// "1 hr 12 min" style used in headers.
String formatLongDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h == 0) return '$m min';
  return m == 0 ? '$h hr' : '$h hr $m min';
}

/// "1 song", "3 songs".
/// A 0–1 fraction as a whole percentage, e.g. `0.375` → `38%`.
String formatPercent(double fraction) => '${(fraction * 100).round()}%';

String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

/// The non-empty [parts] joined by [dotSeparator].
String joinDot(Iterable<Object?> parts) => parts.where((p) => p != null && '$p'.isNotEmpty).join(dotSeparator);

const dotSeparator = '  ·  ';
