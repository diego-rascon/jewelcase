import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Pads a sliver to the page gutters. Lists of [rows] (song rows, which pad
/// their own content by [Space.rowInset]) reach that much past the gutters,
/// so their content lines up with the rest of the page.
class Gutter extends StatelessWidget {
  const Gutter({super.key, required this.sliver, this.rows = false, this.top = 0, this.bottom = 0});

  /// A box child instead of a sliver.
  Gutter.box({super.key, required Widget child, this.rows = false, this.top = 0, this.bottom = 0})
    : sliver = SliverToBoxAdapter(child: child);

  final Widget sliver;
  final bool rows;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final side = context.layout.gutter - (rows ? Space.rowInset : 0);
    return SliverPadding(padding: EdgeInsets.fromLTRB(side, top, side, bottom), sliver: sliver);
  }
}
