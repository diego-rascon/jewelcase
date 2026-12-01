import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:jewelcase/shared/theme/app_theme.dart';
import 'package:jewelcase/shared/widgets/controls/thin_slider.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('an interactive slider builds valid semantics: its value and where a step takes it', (tester) async {
    final semantics = tester.ensureSemantics();
    double? set;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: ThinSlider(value: 0.5, onChanged: (_) {}, onChangeEnd: (v) => set = v),
            ),
          ),
        ),
      ),
    );

    // A slider that can step but doesn't say what it steps to fails an
    // assertion on every frame.
    expect(tester.takeException(), isNull);
    final node = tester.getSemantics(find.byType(ThinSlider));
    expect(node.value, '50%');
    expect(node.increasedValue, isNotEmpty);
    expect(node.decreasedValue, isNotEmpty);

    tester.semantics.performAction(find.semantics.byValue('50%'), SemanticsAction.increase);
    expect(set, greaterThan(0.5));
    semantics.dispose();
  });
}
