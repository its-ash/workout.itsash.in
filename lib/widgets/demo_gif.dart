import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

/// Animated exercise demo from `assets/gifs/`. The GIFs are drawn on white,
/// so they sit on a white rounded tile framed by a subtle neutral hairline.
class DemoGif extends StatelessWidget {
  const DemoGif(this.asset, {super.key, this.size, this.radius = UiRadius.md, this.semanticLabel});

  final String asset;

  /// Square size. Null fills the width at the GIF's own aspect ratio.
  final double? size;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final outlineColor = context.colors.isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: outlineColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1).clamp(0, radius)),
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          cacheWidth: size == null ? null : (size! * dpr).round(),
          gaplessPlayback: true,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          errorBuilder: (context, _, _) => SizedBox(
            width: size,
            height: size ?? 200,
            child: Icon(Icons.fitness_center_rounded, color: context.colors.textSubtle),
          ),
        ),
      ),
    );
  }
}
