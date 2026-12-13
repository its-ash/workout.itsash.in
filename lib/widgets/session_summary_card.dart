import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/blueprint.dart';
import '../core/sessions.dart';
import '../theme/bento_palette.dart';

/// A finished session, for the summary image and the calendar event.
class SessionSummary {
  const SessionSummary({required this.session, required this.begin, required this.end, this.completedSets});

  final WorkoutSession session;
  final DateTime begin;
  final DateTime end;
  final int? completedSets;

  int get seconds => end.difference(begin).inSeconds;
  List<WorkoutExercise> get exercises => session.exercises;
  int get loggedSets => completedSets ?? session.totalSets;

  String get calendarTitle {
    final prefix = session.split.hasWeeklyCycle ? 'W${session.week} ${session.dayLabel}' : session.dayLabel;
    return 'Workout · $prefix · ${session.title}';
  }

  String get calendarDetails => exercises.map((e) => '• ${e.name} — ${e.summaryPlan}').join('\n');

  String get fileName {
    String p(int n) => n.toString().padLeft(2, '0');
    return 'workout_${begin.year}-${p(begin.month)}-${p(begin.day)}_${p(begin.hour)}${p(begin.minute)}.png';
  }
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _time(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String summaryDate(DateTime t) => '${_days[t.weekday - 1]}, ${t.day} ${_months[t.month - 1]} ${t.year}';

/// Duration as `1 h 05 min` or `42 min` (at least 1 min).
String summaryDuration(int seconds) {
  final mins = (seconds / 60).round().clamp(1, 1 << 30);
  return mins >= 60 ? '${mins ~/ 60} h ${(mins % 60).toString().padLeft(2, '0')} min' : '$mins min';
}

/// Shareable Obsidian Dark + Electric Volt summary card (360 dp -> 1080 px at 3x).
class SessionSummaryCard extends StatelessWidget {
  const SessionSummaryCard({super.key, required this.summary});

  static const width = 360.0;

  final SessionSummary summary;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final s = summary.session;
    final exercises = summary.exercises;
    final eyebrow = s.split.hasWeeklyCycle
        ? 'WEEK ${s.week} · ${cycleWeekOf(s.week, profile: s.profile).shortName.toUpperCase()} · ${s.dayLabel.toUpperCase()}'
        : '${s.split.shortLabelFor(s.profile).toUpperCase()} · ${s.dayLabel.toUpperCase()}';

    return Container(
      width: width,
      color: b.canvas,
      padding: const EdgeInsets.all(20),
      child: UiColumn(
        gap: UiSpace.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: b.volt.fill, borderRadius: BorderRadius.circular(BentoRadius.card)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.fitness_center_rounded, color: b.volt.ink, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'WORKOUT',
                      style: t.labelLarge?.copyWith(color: b.volt.ink, letterSpacing: 1.6, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: b.volt.badge,
                        borderRadius: BorderRadius.circular(BentoRadius.pill),
                      ),
                      child: Text(
                        'DONE',
                        style: t.labelSmall?.copyWith(color: b.volt.fill, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  eyebrow,
                  style: t.labelSmall?.copyWith(color: b.volt.muted, letterSpacing: 1.0, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  s.title,
                  style: t.headlineSmall?.copyWith(color: b.volt.ink, fontWeight: FontWeight.w800),
                ),
                Text(summaryDate(summary.begin), style: t.bodySmall?.copyWith(color: b.volt.muted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: b.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: b.hairline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(icon: Icons.timer_outlined, label: 'Duration', value: summaryDuration(summary.seconds)),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.schedule_rounded,
                    label: 'Time',
                    value: '${_time(summary.begin)}–${_time(summary.end)}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.fitness_center_rounded,
                    label: 'Sets',
                    value: '${summary.loggedSets}/${s.totalSets}',
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: b.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: b.hairline),
            ),
            child: UiColumn(
              gap: UiSpace.sm,
              children: [
                for (var i = 0; i < exercises.length; i++)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          exercises[i].isCardio ? 'END' : (exercises[i].pair ?? '${i + 1}'.padLeft(2, '0')),
                          style: t.labelSmall?.copyWith(
                            color: context.colors.isDark ? b.volt.fill : b.volt.muted,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exercises[i].name,
                              style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                            ),
                            Text(exercises[i].summaryPlan, style: t.bodySmall?.copyWith(color: b.inkMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Text(
            'workout.itsash.in',
            textAlign: TextAlign.center,
            style: t.labelSmall?.copyWith(color: b.inkSubtle),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return Column(
      children: [
        Icon(icon, size: 16, color: context.colors.isDark ? b.volt.fill : b.volt.muted),
        const SizedBox(height: 4),
        Text(
          value,
          style: context.text.titleSmall?.copyWith(
            color: b.ink,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(label, style: context.text.labelSmall?.copyWith(color: b.inkMuted)),
      ],
    );
  }
}
