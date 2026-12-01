import 'dart:async';

import 'package:jewelcase/features/player/queue/queue_row.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/layout/bottom_inset.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The play queue: what's on now and what's up next. Drag to reorder, swipe
/// or ✕ to remove, tap to jump. Takes its colors from the theme in scope, so
/// it fits both the neutral sidebar and Now Playing.
class QueueView extends StatelessWidget {
  const QueueView({super.key, this.controller, this.header, this.onClose});

  /// Side panels: puts a "Queue" title with a close button at the top.
  final VoidCallback? onClose;

  /// Scrolls along above the list, such as a sheet's drag handle.
  final Widget? header;

  /// The scroll controller, such as the one a [DraggableScrollableSheet] hands out.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    // `upNext` is cached by the controller, so a new list means the queue changed.
    final (current, upNext) = context.select<PlayerController, (Song?, List<(int, Song)>)>(
      (p) => (p.current, p.upNext),
    );
    if (current == null) {
      return Center(child: Text('Nothing in the queue', style: context.text.bodyLarge));
    }
    final heading = context.text.titleMedium;
    return CustomScrollView(
      controller: controller,
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        if (onClose != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.sm, Space.xs),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: Text('Queue', style: context.text.titleLarge)),
                  IconButton(tooltip: 'Close queue', onPressed: onClose, icon: const Icon(LucideIcons.x)),
                ],
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
          sliver: SliverToBoxAdapter(child: Text('Now playing', style: heading)),
        ),
        SliverToBoxAdapter(child: QueueRow(song: current, current: true)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xs),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(child: Text('Up next', style: heading)),
                if (upNext.isNotEmpty) Text(plural(upNext.length, 'song'), style: context.mutedText.bodySmall),
              ],
            ),
          ),
        ),
        if (upNext.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(Space.lg),
            sliver: SliverToBoxAdapter(child: Text('End of queue', style: context.mutedText.bodyMedium)),
          )
        else
          _UpNext(upNext: upNext),
        SliverToBoxAdapter(child: SizedBox(height: Space.xxl + bottomInset(context))),
      ],
    );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext({required this.upNext});

  final List<(int, Song)> upNext;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final scheme = context.colors;
    return SliverReorderableList(
      itemCount: upNext.length,
      onReorderItem: (from, to) {
        if (from != to) unawaited(guarded(context, () => p.move(upNext[from].$1, upNext[to].$1)));
      },
      itemBuilder: (context, i) {
        final (index, song) = upNext[i];
        void remove() => guarded(context, () => p.removeAt(index));
        return Dismissible(
          key: ValueKey('q$index-${song.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => remove(),
          background: Container(
            alignment: Alignment.centerRight,
            margin: const EdgeInsets.symmetric(horizontal: QueueRow.inset),
            padding: const EdgeInsets.only(right: Space.lg),
            decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: Radii.md),
            child: Icon(LucideIcons.trash2, color: scheme.onErrorContainer),
          ),
          child: QueueRow(
            song: song,
            onTap: () => guarded(context, () => p.jumpTo(index)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Remove',
                  iconSize: IconSizes.small,
                  onPressed: remove,
                  icon: const Icon(LucideIcons.x),
                ),
                ReorderableDragStartListener(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                    child: Icon(LucideIcons.gripVertical, color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
