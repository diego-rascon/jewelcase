import 'package:flutter_test/flutter_test.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every filled icon parses and fits the 24px grid', () {
    for (final icon in FilledIcons.all) {
      final b = icon.path.getBounds();
      expect(b.isEmpty, isFalse);
      expect(b.left >= 0 && b.top >= 0 && b.right <= 24 && b.bottom <= 24, isTrue);
    }
  });

  test('a rect rewritten as a path keeps its bounds', () {
    final b = FilledIcons.pause.path.getBounds();
    for (final (actual, want) in [(b.left, 5.0), (b.top, 3.0), (b.right, 19.0), (b.bottom, 21.0)]) {
      expect(actual, closeTo(want, 0.05));
    }
  });

  testWidgets('paints the path when filled, the outline glyph when not', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [FilledIcon(FilledIcons.play, size: 20), FilledIcon(FilledIcons.star, filled: false)]),
      ),
    );
    expect(tester.getSize(find.byType(FilledIcon).first), const Size.square(20));
    expect(find.byIcon(FilledIcons.star.outline), findsOneWidget);
    expect(find.byIcon(FilledIcons.play.outline), findsNothing);
  });
}
