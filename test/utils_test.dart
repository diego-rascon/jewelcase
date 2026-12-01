import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:jewelcase/shared/utils/compare.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/utils/paging.dart';

void main() {
  group('compare', () {
    test('compareText ignores case and treats null as empty', () {
      expect(compareText('abc', 'ABD'), lessThan(0));
      expect(compareText(null, 'a'), lessThan(0));
      expect(compareText('B', 'b'), 0);
    });

    test('compareNewest puts the newest first and missing dates last', () {
      final old = DateTime(2020);
      final recent = DateTime(2024);
      final sorted = [old, null, recent]..sort(compareNewest);
      expect(sorted, [recent, old, null]);
    });

    test('compareBy takes the first comparison that is not a tie', () {
      expect(compareBy([() => 0, () => -1, () => 1]), -1);
      expect(compareBy([() => 0]), 0);
    });

    test('stableSorted keeps the order of ties', () {
      final words = ['bb', 'a', 'cc', 'd', 'ee'];
      expect(stableSorted(words, (a, b) => a.length.compareTo(b.length)), ['a', 'd', 'bb', 'cc', 'ee']);
      expect(words.first, 'bb', reason: 'the input is left alone');
    });
  });

  group('offsetPaging', () {
    test('requests each page from the end of the last, until one comes back short', () async {
      final offsets = <int>[];
      final paging = offsetPaging<int>(2, (offset) async {
        offsets.add(offset);
        return offset < 4 ? [offset, offset + 1] : [offset];
      });
      addTearDown(paging.dispose);
      for (var i = 0; i < 4; i++) {
        paging.fetchNextPage();
        await pumpEventQueue();
      }
      expect(offsets, [0, 2, 4]);
      expect(paging.items, [0, 1, 2, 3, 4]);
      expect(paging.hasNextPage, isFalse);
    });
  });

  test('formatting', () {
    expect(formatDuration(const Duration(minutes: 3, seconds: 7)), '3:07');
    expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 45)), '1:02:45');
    expect(formatLongDuration(const Duration(hours: 1, minutes: 12)), '1 hr 12 min');
    expect(formatPercent(0.375), '38%');
    expect(formatPercent(1), '100%');
    expect(plural(1, 'song'), '1 song');
    expect(plural(3, 'song'), '3 songs');
    expect(
      joinDot(['a', null, '', 'b']),
      'a$dotSeparator'
      'b',
    );
  });
}
