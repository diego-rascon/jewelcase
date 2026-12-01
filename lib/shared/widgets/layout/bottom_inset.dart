import 'package:material_ui/material_ui.dart';

/// Ends a scroll view with room for what floats over the bottom of the
/// content (the desktop player bar, or the phone mini player and tab bar,
/// passed down as `MediaQuery` padding), so the last items can scroll clear
/// of it. Use [bottomInset] for a box list's own padding.
class BottomInset extends StatelessWidget {
  const BottomInset({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(child: SizedBox(height: bottomInset(context)));
}

double bottomInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;
