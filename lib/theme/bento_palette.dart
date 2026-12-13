import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/profile.dart';

/// Brand accent for Male variant: Electric Volt Chartreuse on Obsidian Charcoal.
const maleWorkoutAccent = Color(0xFFCCF82A);

/// Brand accent for Female variant: Luminous Rose Pink on Obsidian Plum-Charcoal.
const femaleWorkoutAccent = Color(0xFFFF92B8);

Color workoutAccentFor(WorkoutProfile profile) => profile.isFemale ? femaleWorkoutAccent : maleWorkoutAccent;

/// Provides the active [WorkoutProfile] to every route, sheet, and dialog so
/// [BentoPalette.of] switches seamlessly between Male Volt and Female Rose Pink.
class WorkoutProfileScope extends InheritedWidget {
  const WorkoutProfileScope({super.key, required this.profile, required super.child});

  final WorkoutProfile profile;

  static WorkoutProfile maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorkoutProfileScope>()?.profile ?? WorkoutProfile.male;

  @override
  bool updateShouldNotify(WorkoutProfileScope oldWidget) => profile != oldWidget.profile;
}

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
    volt: AppTone(fill: maleWorkoutAccent, ink: Color(0xFF0D1009), muted: Color(0xFF33420D), badge: Color(0xFF0D1009)),
    ink: Color(0xFFF4F7F4),
    inkMuted: Color(0xFF9AA39C),
    inkSubtle: Color(0xFF6B736D),
  );

  static const light = BentoPalette(
    canvas: Color(0xFFF5F7F2),
    card: Color(0xFFFFFFFF),
    neutralCard: Color(0xFFEAEFE5),
    hairline: Color(0xFFE0E5DC),
    volt: AppTone(fill: maleWorkoutAccent, ink: Color(0xFF0D1009), muted: Color(0xFF33420D), badge: Color(0xFF0D1009)),
    ink: Color(0xFF101311),
    inkMuted: Color(0xFF565E58),
    inkSubtle: Color(0xFF7B847E),
  );

  static const femaleDark = BentoPalette(
    canvas: Color(0xFF120E10),
    card: Color(0xFF1B1518),
    neutralCard: Color(0xFF261E22),
    hairline: Color(0xFF32272C),
    volt: AppTone(
      fill: femaleWorkoutAccent,
      ink: Color(0xFF1A0A12),
      muted: Color(0xFF521B35),
      badge: Color(0xFF1A0A12),
    ),
    ink: Color(0xFFFAF4F6),
    inkMuted: Color(0xFFB09CA4),
    inkSubtle: Color(0xFF7D6A72),
  );

  static const femaleLight = BentoPalette(
    canvas: Color(0xFFFDF6F8),
    card: Color(0xFFFFFFFF),
    neutralCard: Color(0xFFF5E8ED),
    hairline: Color(0xFFE9D8DF),
    volt: AppTone(
      fill: femaleWorkoutAccent,
      ink: Color(0xFF1A0A12),
      muted: Color(0xFF521B35),
      badge: Color(0xFF1A0A12),
    ),
    ink: Color(0xFF1A1014),
    inkMuted: Color(0xFF635058),
    inkSubtle: Color(0xFF8C7680),
  );

  static BentoPalette of(BuildContext context) {
    final isDark = context.colors.isDark;
    final profile = WorkoutProfileScope.maybeOf(context);
    return switch ((profile, isDark)) {
      (WorkoutProfile.male, true) => dark,
      (WorkoutProfile.male, false) => light,
      (WorkoutProfile.female, true) => femaleDark,
      (WorkoutProfile.female, false) => femaleLight,
    };
  }
}

abstract final class BentoRadius {
  static const double card = 24;
  static const double row = 18;
  static const double inner = 16;
  static const double pill = 999;
}
