import 'package:jewelcase/shared/platform/breakpoints.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:material_ui/material_ui.dart';

/// Card widths aimed for, on narrow and other screens.
const _compactCardWidth = 150.0;
const _cardWidth = 190.0;
const _minColumns = 2;
const _maxColumns = 12;

/// Room for two lines of text under a card's square artwork.
const _cardTextHeight = 52.0;

/// Grid that fits cards of roughly [_cardWidth] (smaller on narrow screens)
/// and leaves room for two lines of text under the square artwork.
SliverGridDelegate cardGrid(double crossAxisExtent) {
  const spacing = Space.xl;
  final targetWidth = crossAxisExtent < Breakpoints.compactGrid ? _compactCardWidth : _cardWidth;
  final count = ((crossAxisExtent + spacing) / (targetWidth + spacing)).floor().clamp(_minColumns, _maxColumns);
  final cell = (crossAxisExtent - spacing * (count - 1)) / count;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: count,
    crossAxisSpacing: spacing,
    mainAxisSpacing: Space.xxl,
    mainAxisExtent: cell + _cardTextHeight,
  );
}

/// A grid of cards ([cardGrid]) within the page gutters.
class CardGridSliver extends StatelessWidget {
  const CardGridSliver({super.key, required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => CardGridLayout(
    builder: (grid) => SliverGrid.builder(gridDelegate: grid, itemCount: itemCount, itemBuilder: itemBuilder),
  );
}

/// Lays out a grid sliver built by [builder] within the page gutters, with
/// the [cardGrid] for the space it gets.
class CardGridLayout extends StatelessWidget {
  const CardGridLayout({super.key, required this.builder});

  final Widget Function(SliverGridDelegate grid) builder;

  @override
  Widget build(BuildContext context) =>
      Gutter(sliver: SliverLayoutBuilder(builder: (context, c) => builder(cardGrid(c.crossAxisExtent))));
}
