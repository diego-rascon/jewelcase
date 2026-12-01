import 'dart:math';

/// How long a track must play before it counts as listened to: half the track
/// or 4 minutes, whichever comes first. Tracks under 30 seconds never count.
Duration? scrobbleThreshold(Duration total) {
  if (total.inSeconds < 30) return null;
  return Duration(seconds: min(total.inSeconds ~/ 2, 240));
}

/// The order [upcoming] goes back to when shuffle is turned off: carry on from
/// the current song (at original position [current]) in the original order,
/// then the still-unplayed songs that came before it.
List<T> unshuffledOrder<T>(Iterable<T> upcoming, double Function(T) orderOf, double current) {
  int byOrder(T a, T b) => orderOf(a).compareTo(orderOf(b));
  return [
    ...upcoming.where((x) => orderOf(x) > current).toList()..sort(byOrder),
    ...upcoming.where((x) => orderOf(x) <= current).toList()..sort(byOrder),
  ];
}
