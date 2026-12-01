import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a bottom sheet holding a list of rows, up to most of the screen's
/// height, and returns what it pops with.
///
/// On the root navigator, so the sheet covers the tab bar and mini player
/// rather than sliding up inside the current section.
Future<T?> showListSheet<T>(BuildContext context, {required List<Widget> Function(BuildContext) builder}) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: Sizes.fieldMaxWidth),
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * _maxHeight),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md + MediaQuery.paddingOf(context).bottom),
          children: builder(context),
        ),
      ),
    );

/// The share of the screen's height a list sheet can take.
const _maxHeight = 0.7;
