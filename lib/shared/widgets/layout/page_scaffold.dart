import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/layout/bottom_inset.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of every list page: its title, an optional [header] under it,
/// then [slivers], ending clear of the floating player.
///
/// As a section's root the title is a large heading at the top of the scroll
/// view, with [actions] beside it. Pushed (a genre, or a section opened from
/// the phone Library overview) the title and [actions] move into an app bar
/// with a back button.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    this.actions = const [],
    this.header,
    required this.slivers,
    this.onRefresh,
    this.controller,
  });

  final String title;
  final List<Widget> actions;

  /// Controls for the whole page, such as filter chips or a search field.
  final Widget? header;
  final List<Widget> slivers;

  /// Enables pull-to-refresh.
  final RefreshCallback? onRefresh;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final root = ModalRoute.of(context)?.isFirst ?? true;
    final gutter = context.layout.gutter;
    final top = [
      if (root)
        Row(
          spacing: Space.sm,
          children: [
            Expanded(child: Text(title, style: context.text.headlineMedium)),
            ...actions,
          ],
        ),
      ?header,
    ];
    Widget scroll = CustomScrollView(
      controller: controller,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, root ? Space.xxl : Space.md, gutter, top.isEmpty ? 0 : Space.xl),
          sliver: SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.lg, children: top),
          ),
        ),
        ...slivers,
        const SliverToBoxAdapter(child: SizedBox(height: Space.section)),
        const BottomInset(),
      ],
    );
    if (onRefresh != null) scroll = RefreshIndicator(onRefresh: onRefresh!, child: scroll);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: root
          ? null
          : AppBar(
              title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              actions: actions,
            ),
      body: SafeArea(bottom: false, child: scroll),
    );
  }
}
