import 'package:collection/collection.dart';

/// Case-insensitive text order; missing text sorts as empty.
int compareText(String? a, String? b) => (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase());

/// Newest first; missing dates last.
int compareNewest(DateTime? a, DateTime? b) => switch ((a, b)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final a?, final b?) => b.compareTo(a),
};

/// Chains comparisons: the first that isn't a tie decides.
int compareBy(Iterable<int Function()> comparisons) {
  for (final c in comparisons) {
    final r = c();
    if (r != 0) return r;
  }
  return 0;
}

/// [items] sorted by [compare], keeping the given order of ties.
List<T> stableSorted<T>(Iterable<T> items, Comparator<T> compare) => [...items]..stableSort(compare);

extension StableSort<T> on List<T> {
  /// Sorts in place, keeping the order of ties ([List.sort] doesn't).
  void stableSort(Comparator<T> compare) => mergeSort(this, compare: compare);
}
