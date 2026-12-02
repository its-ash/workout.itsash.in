import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../theme/bento_palette.dart';

/// Matte dark charcoal or Electric Volt rounded container with crisp hairline.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.color,
    this.radius = BentoRadius.card,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.borderColor,
    this.glow = false,
    this.semanticLabel,
  });

  final Widget child;
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final bool glow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final br = BorderRadius.circular(radius);

    Widget inner = Padding(padding: padding, child: child);
    if (onTap != null) {
      inner = InkWell(onTap: onTap, borderRadius: br, child: inner);
    }

    final material = Material(
      color: color ?? b.card,
      shape: RoundedRectangleBorder(
        borderRadius: br,
        side: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: inner,
    );

    final widget = glow
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: br,
              boxShadow: [
                BoxShadow(
                  color: b.volt.fill.withValues(alpha: context.colors.isDark ? 0.22 : 0.30),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: material,
          )
        : material;

    return Semantics(container: true, button: onTap != null, label: semanticLabel, child: widget);
  }
}

/// Circular dark or Volt icon button matching the reference header controls.
class BentoCircleButton extends StatelessWidget {
  const BentoCircleButton(
    this.icon, {
    super.key,
    required this.tooltip,
    this.onPressed,
    this.size = 42,
    this.iconSize = 20,
    this.fill,
    this.iconColor,
    this.bordered = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? fill;
  final Color? iconColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final bg = fill ?? b.card;
    final fg = iconColor ?? b.ink;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: onPressed != null,
        label: tooltip,
        child: Material(
          color: bg,
          shape: CircleBorder(side: bordered ? BorderSide(color: b.hairline) : BorderSide.none),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: iconSize, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

/// Signature solid jet-black pill CTA button (`Start Workout ->`) placed inside
/// an Electric Volt hero card, or Volt pill CTA inside dark cards.
class VoltPillButton extends StatelessWidget {
  const VoltPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.dark = true,
    this.trailing = Icons.arrow_forward_rounded,
  });

  final String label;
  final VoidCallback onTap;
  final bool dark;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final bg = dark ? b.volt.ink : b.volt.fill;
    final fg = dark ? Colors.white : b.volt.ink;

    return Material(
      color: bg,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w700),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), Icon(trailing, size: 18, color: fg)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Flush dark bottom navigation bar with Electric Volt active icon + label,
/// matching Screen 2 & Screen 3 of the reference UI.
class VoltBottomNav extends StatelessWidget {
  const VoltBottomNav({super.key, required this.index, required this.onChanged, this.cardioActive = false});

  final int index;
  final ValueChanged<int> onChanged;
  final bool cardioActive;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    final items = <(IconData, IconData, String, bool)>[
      (Icons.home_outlined, Icons.home_rounded, 'Home', false),
      (Icons.directions_run_outlined, Icons.directions_run_rounded, 'Cardio', cardioActive),
      (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Plan', false),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: b.card,
        border: Border(top: BorderSide(color: b.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 6, 12, safeBottom + 6),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _NavTab(
                  icon: index == i ? items[i].$2 : items[i].$1,
                  label: items[i].$3,
                  selected: index == i,
                  dot: items[i].$4,
                  onTap: () => onChanged(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.dot,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool dot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final activeColor = context.colors.isDark ? b.volt.fill : b.ink;
    final color = selected ? activeColor : b.inkSubtle;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, size: 23, color: color),
                    if (dot)
                      Positioned(
                        top: -1,
                        right: -3,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
