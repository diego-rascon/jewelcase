import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/shadows.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/detail/shuffle_toggle.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a `DetailPage`: a big cover, the page's info, and its buttons.
/// Wide: the cover beside the info, buttons below it starting with Play.
/// Phones: the cover centered above, buttons ending with Play.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.cover,
    this.kicker,
    required this.title,
    this.subtitle,
    this.meta,
    required this.onPlay,
    required this.actions,
    this.menu,
    required this.tinted,
  });

  /// The largest the cover gets on phones.
  static const _maxPhoneCover = 340.0;
  static const _phoneCoverShare = 0.8;

  /// The Play button is at least this wide, so it doesn't shrink to its label.
  static const _playMinWidth = 120.0;

  final Widget cover;
  final String? kicker;
  final String title;
  final Widget? subtitle;
  final Widget? meta;
  final VoidCallback? onPlay;
  final List<Widget> actions;
  final Widget? menu;

  /// Gives a widget the art's accent (see `DetailPage.tintCoverId`).
  final Widget Function(Widget child) tinted;

  @override
  Widget build(BuildContext context) {
    final layout = context.layout;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: Space.xs,
      children: [
        if (kicker != null)
          Text(kicker!.toUpperCase(), style: context.mutedText.labelMedium?.copyWith(letterSpacing: 1.6)),
        Text(
          title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: layout.pick(phone: context.text.headlineSmall, wide: context.text.displaySmall),
        ),
        if (subtitle != null) tinted(subtitle!),
        if (meta != null) DefaultTextStyle.merge(style: context.mutedText.bodyMedium, child: meta!),
      ],
    );
    final buttons = [...actions.map(tinted), ?menu];
    final shadowed = DecoratedBox(
      decoration: const BoxDecoration(borderRadius: Radii.md, boxShadow: Shadows.lg),
      child: cover,
    );

    if (layout.wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: Space.xxxl,
        children: [
          SizedBox(width: Sizes.sidebarWidth, child: shadowed),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: Space.xl,
              children: [
                info,
                IconButtonTheme(
                  data: smallIconButtons,
                  child: Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      tinted(
                        FilledButton.icon(
                          onPressed: onPlay,
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            minimumSize: const Size(_playMinWidth, Sizes.largeButton),
                          ),
                          icon: const FilledIcon(FilledIcons.play, size: IconSizes.medium),
                          label: const Text('Play'),
                        ),
                      ),
                      tinted(const ShuffleToggle()),
                      ...buttons,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final coverSize = ((layout.width - 2 * layout.gutter) * _phoneCoverShare).clamp(0.0, _maxPhoneCover);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: SizedBox(width: coverSize, child: shadowed),
        ),
        const SizedBox(height: Space.xxl),
        info,
        const SizedBox(height: Space.md),
        IconButtonTheme(
          data: smallIconButtons,
          child: Row(
            children: [
              ...buttons,
              const Spacer(),
              tinted(const ShuffleToggle()),
              const SizedBox(width: Space.sm),
              tinted(
                IconButton.filled(
                  tooltip: 'Play',
                  onPressed: onPlay,
                  iconSize: IconSizes.large,
                  style: IconButton.styleFrom(fixedSize: const Size.square(Sizes.largeButton)),
                  icon: const FilledIcon(FilledIcons.play),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
