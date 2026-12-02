import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

/// Electric Volt Chartreuse (#CCF82A) on Obsidian Charcoal (#0D0F0E) palette
/// inspired by modern athletic dark fitness interfaces.
class AppTone {
  const AppTone({required this.fill, required this.ink, required this.muted, required this.badge});

  final Color fill;
  final Color ink;
  final Color muted;
  final Color badge;
}

class BentoPalette {
  const BentoPalette({
    required this.canvas,
    required this.card,
    required this.neutralCard,
    required this.hairline,
    required this.volt,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
  });

  final Color canvas;
  final Color card;
  final Color neutralCard;
  final Color hairline;
  final AppTone volt;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;

  static const dark = BentoPalette(
    canvas: Color(0xFF0D0F0E),
    card: Color(0xFF171A18),
    neutralCard: Color(0xFF212623),
    hairline: Color(0xFF262C28),
    volt: AppTone(fill: Color(0xFFCCF82A), ink: Color(0xFF0D1009), muted: Color(0xFF33420D), badge: Color(0xFF0D1009)),
    ink: Color(0xFFF4F7F4),
    inkMuted: Color(0xFF9AA39C),
    inkSubtle: Color(0xFF6B736D),
  );

  static const light = BentoPalette(
    canvas: Color(0xFFF5F7F2),
    card: Color(0xFFFFFFFF),
    neutralCard: Color(0xFFEAEFE5),
    hairline: Color(0xFFE0E5DC),
    volt: AppTone(fill: Color(0xFFCCF82A), ink: Color(0xFF0D1009), muted: Color(0xFF33420D), badge: Color(0xFF0D1009)),
    ink: Color(0xFF101311),
    inkMuted: Color(0xFF565E58),
    inkSubtle: Color(0xFF7B847E),
  );

  static BentoPalette of(BuildContext context) => context.colors.isDark ? dark : light;
}

abstract final class BentoRadius {
  static const double card = 24;
  static const double row = 18;
  static const double inner = 16;
  static const double pill = 999;
}
