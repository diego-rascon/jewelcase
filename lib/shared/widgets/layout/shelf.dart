import 'dart:async';

import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/layout/section_header.dart';
import 'package:jewelcase/shared/widgets/layout/snap_to_item_physics.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontally scrolling row of cards (or of any items: a column of song
/// rows, a stack of tiles) under a [SectionHeader], with arrow buttons in the
/// wide layout. Ends with a section's spacing below it.
class Shelf extends StatefulWidget {
  const Shelf({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.itemWidth = cardWidth,
    this.height = cardHeight,
    this.spacing = Space.lg,
    this.rows = false,
    this.onOpen,
  });

  /// The size of an album card in a shelf.
  static const cardWidth = 170.0;
  static const cardHeight = 230.0;

  /// The size of an artist card, which has a single line of text.
  static const artistCardWidth = 150.0;
  static const artistCardHeight = 210.0;

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double itemWidth;

  /// `null` sizes the shelf to its tallest item. It then builds every item up
  /// front, so keep such shelves short.
  final double? height;
  final double spacing;

  /// Items are song rows, which pad themselves by [Space.rowInset]: the shelf
  /// pads that much less, so their content lines up with the title.
  final bool rows;

  /// See [SectionHeader.onOpen].
  final VoidCallback? onOpen;

  @override
  State<Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<Shelf> {
  final _scroll = ScrollController();

  double get _extent => widget.itemWidth + widget.spacing;

  /// The desktop arrows: about a screenful, landing on an item.
  void _page(int dir) {
    final position = _scroll.position;
    final target = snapOffset(
      position.pixels + dir * position.viewportDimension * 0.8,
      _extent,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    unawaited(_scroll.animateTo(target, duration: Motion.slow, curve: Motion.enter));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.layout;
    final height = widget.height;
    final padding = EdgeInsets.symmetric(horizontal: layout.gutter - (widget.rows ? Space.rowInset : 0));
    final physics = SnapToItemPhysics(extent: _extent);
    Widget item(BuildContext context, int i) =>
        SizedBox(width: widget.itemWidth, child: widget.itemBuilder(context, i));
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: layout.gutter),
            child: SectionHeader(
              widget.title,
              onOpen: widget.onOpen,
              trailing: layout.wide
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(onPressed: () => _page(-1), icon: const Icon(LucideIcons.chevronLeft)),
                        IconButton(onPressed: () => _page(1), icon: const Icon(LucideIcons.chevronRight)),
                      ],
                    )
                  : null,
            ),
          ),
          if (height == null)
            SingleChildScrollView(
              controller: _scroll,
              physics: physics,
              scrollDirection: Axis.horizontal,
              padding: padding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: widget.spacing,
                children: [for (var i = 0; i < widget.itemCount; i++) item(context, i)],
              ),
            )
          else
            SizedBox(
              height: height,
              child: ListView.separated(
                controller: _scroll,
                physics: physics,
                scrollDirection: Axis.horizontal,
                padding: padding,
                itemCount: widget.itemCount,
                separatorBuilder: (_, _) => SizedBox(width: widget.spacing),
                itemBuilder: item,
              ),
            ),
        ],
      ),
    );
  }
}
