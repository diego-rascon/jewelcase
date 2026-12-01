import 'package:jewelcase/shared/theme/motion.dart';
import 'package:material_ui/material_ui.dart';

/// A mode's icon (shuffle, repeat), with a dot below it while the mode is on.
class ModeIcon extends StatelessWidget {
  const ModeIcon({super.key, required this.icon, required this.on, required this.color});

  static const _dot = 4.0;

  final IconData icon;
  final bool on;
  final Color color;

  @override
  // The dot hangs below the icon without taking layout space, so the icon
  // stays centered in the button's hover circle.
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      Icon(icon),
      Positioned(
        bottom: -1.5 * _dot,
        child: AnimatedOpacity(
          opacity: on ? 1 : 0,
          duration: Motion.fast,
          child: Container(
            width: _dot,
            height: _dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    ],
  );
}
