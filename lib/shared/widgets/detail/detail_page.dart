import 'dart:async';

import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/art_palette.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/detail/detail_header.dart';
import 'package:jewelcase/shared/widgets/layout/bottom_inset.dart';
import 'package:jewelcase/shared/widgets/media/art_tinted.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Scaffold for album / artist / playlist pages: a [DetailHeader] with a big
/// cover and primary actions, followed by [slivers].
///
/// The header scrolls away with its art-tinted gradient. The top bar stays
/// clear over it and fades to the page background, with a bottom border, as
/// the content below the header reaches it.
class DetailPage extends StatefulWidget {
  const DetailPage({
    super.key,
    required this.cover,
    this.tintCoverId,
    this.kicker,
    required this.title,
    this.subtitle,
    this.meta,
    required this.onPlay,
    this.actions = const [],
    this.menu,
    required this.slivers,
  });

  final Widget cover;

  /// Cover art whose colors tint the page: a gradient down the header
  /// ([ArtPalette.glow], so even colorless art casts one), plus
  /// the Play and Shuffle buttons, [actions] and [subtitle], which get the
  /// art's accent as their theme's `primary` (so a favorited star or a
  /// downloaded album shows it). Without it, the page stays neutral.
  final String? tintCoverId;

  /// Small all-caps label above the title (the artist page's "ARTIST").
  final String? kicker;
  final String title;
  final Widget? subtitle;

  /// A line of details under the subtitle, usually a `Text` of `joinDot`
  /// parts, set in muted body text.
  final Widget? meta;

  /// Starts playback; `shuffle` is the player's shuffle mode, which the
  /// Shuffle toggle next to Play sets. `null` disables Play.
  final Future<void> Function(bool shuffle)? onPlay;

  /// Icon buttons such as favorite and download: on the left of the button
  /// row on phones, after Play and Shuffle in the wide layout.
  final List<Widget> actions;

  /// The page's "more" button, after [actions] in the button row.
  final Widget? menu;
  final List<Widget> slivers;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  /// The glow's strength at the top of the header, fading out below.
  static const _glowAlpha = 0.5;

  /// How far the page scrolls while the top bar fades in.
  static const _fadeDistance = 32.0;

  final _headerKey = GlobalKey();

  /// The top bar's opacity: 0 over the header, 1 once the content below it
  /// reaches the bar.
  final _barShade = ValueNotifier<double>(0);

  @override
  void dispose() {
    _barShade.dispose();
    super.dispose();
  }

  double get _barHeight => MediaQuery.paddingOf(context).top + kToolbarHeight;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final header = _headerKey.currentContext?.size?.height;
    if (header == null) return false;
    // The header's bottom edge meets the bar's at `header - bar`.
    final start = header - _barHeight - _fadeDistance;
    _barShade.value = ((n.metrics.pixels - start) / _fadeDistance).clamp(0.0, 1.0);
    return false;
  }

  void _play() {
    final shuffle = context.read<PlayerController>().shuffle;
    unawaited(guarded(context, () => widget.onPlay!(shuffle)));
  }

  @override
  Widget build(BuildContext context) => ArtTinted(coverId: widget.tintCoverId, builder: _build);

  Widget _build(BuildContext context, ArtPalette? art) {
    final neutral = context.colors;
    final gutter = context.layout.gutter;
    final accented = context.theme.copyWith(
      colorScheme: neutral.copyWith(
        primary: art?.accent?.primary ?? neutral.primary,
        onPrimary: art?.accent?.onPrimary ?? neutral.onPrimary,
      ),
    );
    Widget tinted(Widget child) => AnimatedTheme(data: accented, duration: Motion.slow, child: child);
    final glow = art?.glow ?? Colors.transparent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder<double>(
          valueListenable: _barShade,
          builder: (context, shade, _) => AppBar(
            backgroundColor: neutral.surface.withValues(alpha: shade),
            shape: Border(
              bottom: BorderSide(color: neutral.outlineVariant.withValues(alpha: shade)),
            ),
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          slivers: [
            // The gradient belongs to the header and scrolls away with it;
            // it starts under the clear top bar.
            SliverToBoxAdapter(
              child: AnimatedContainer(
                key: _headerKey,
                duration: Motion.slow,
                padding: EdgeInsets.fromLTRB(gutter, _barHeight + Space.sm, gutter, Space.xxl),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.55, 1],
                    colors: [
                      glow.withValues(alpha: glow.a * _glowAlpha),
                      glow.withValues(alpha: glow.a * _glowAlpha * 0.35),
                      glow.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: DetailHeader(
                  cover: widget.cover,
                  kicker: widget.kicker,
                  title: widget.title,
                  subtitle: widget.subtitle,
                  meta: widget.meta,
                  onPlay: widget.onPlay == null ? null : _play,
                  actions: widget.actions,
                  menu: widget.menu,
                  tinted: tinted,
                ),
              ),
            ),
            ...widget.slivers,
            const SliverToBoxAdapter(child: SizedBox(height: Space.huge)),
            const BottomInset(),
          ],
        ),
      ),
    );
  }
}
