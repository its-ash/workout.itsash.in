import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../app_state.dart';
import '../core/intervals.dart';
import '../core/plan.dart';
import '../core/stretches.dart';
import '../state/interval_timer.dart';
import '../theme/bento_palette.dart';
import 'bento_widgets.dart';

/// Obsidian dark + Electric Volt conditioning & mobility screen.
class CardioTab extends StatelessWidget {
  const CardioTab({super.key, required this.state, required this.onOpenTimer, required this.onOpenStretches});

  final AppState state;
  final ValueChanged<IntervalTimer> onOpenTimer;
  final VoidCallback onOpenStretches;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final isFemale = state.store.profile.isFemale;
    final walk12330 = state.timerFor(inclineWalk12330Plan.id);
    final secondaryFeatured = state.timerFor(isFemale ? hiitCardioPlan.id : inclineRunHiitPlan.id);
    final morePlans = isFemale
        ? [zone2WalkPlan, inclineRunHiitPlan, intervalWalkPlan, runWalkPlan]
        : [zone2WalkPlan, hiitCardioPlan, intervalWalkPlan, runWalkPlan];

    String statusOf(IntervalTimer timer, String fallback) => timer.running
        ? shortClock(timer.remaining)
        : timer.elapsed > 0 && !timer.finished
        ? 'Paused'
        : fallback;

    return UiColumn(
      gap: UiSpace.lg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Horizontal featured conditioning cards matching Home carousel
        SizedBox(
          height: 212,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                width: 248,
                child: _FeaturedCardioCard(
                  title: '12-3-30 Incline Walk',
                  subtitle: '12% grade · 3.0 mph · ~308 kcal',
                  meta: statusOf(walk12330, '30 min · MICT'),
                  icon: Icons.directions_walk_rounded,
                  volt: true,
                  onTap: () => onOpenTimer(walk12330),
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 248,
                child: _FeaturedCardioCard(
                  title: isFemale ? 'Low-Impact HIIT' : 'Incline Run HIIT',
                  subtitle: isFemale ? '8 × 30s hard / 60s easy ergometer' : '8 × 45s incline run / 60s walk',
                  meta: statusOf(secondaryFeatured, isFemale ? '15 min · HIIT' : '20 min · Run HIIT'),
                  icon: Icons.local_fire_department_rounded,
                  volt: false,
                  onTap: () => onOpenTimer(secondaryFeatured),
                ),
              ),
            ],
          ),
        ),

        // Clean list of remaining cardio timers + stretching
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'More Protocols',
              style: t.titleMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            UiColumn(
              gap: 10,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final plan in morePlans)
                  _ProtocolCard(
                    title: plan.title,
                    subtitle: '${statusOf(state.timerFor(plan.id), '${plan.totalMinutes} min')} · ${plan.subtitle}',
                    icon: Icons.directions_run_rounded,
                    running: state.timerFor(plan.id).running,
                    onTap: () => onOpenTimer(state.timerFor(plan.id)),
                  ),
                _ProtocolCard(
                  title: 'Full-Body Stretching',
                  subtitle: '${stretchingRoutine.length} stretches with demos · ~15 min',
                  icon: Icons.self_improvement_rounded,
                  running: false,
                  onTap: onOpenStretches,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _FeaturedCardioCard extends StatelessWidget {
  const _FeaturedCardioCard({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.icon,
    required this.volt,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String meta;
  final IconData icon;
  final bool volt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final fg = volt ? b.volt.ink : b.ink;
    final muted = volt ? b.volt.muted : b.inkMuted;

    return BentoCard(
      color: volt ? b.volt.fill : b.card,
      radius: 26,
      padding: const EdgeInsets.all(18),
      borderColor: volt ? null : b.hairline,
      glow: volt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta,
                      style: t.labelMedium?.copyWith(color: muted, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w800, height: 1.15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: volt ? Colors.white.withValues(alpha: 0.42) : b.neutralCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: volt ? b.volt.ink : b.volt.fill),
              ),
            ],
          ),
          const Spacer(),
          VoltPillButton(label: 'Start Timer', dark: volt, onTap: onTap),
        ],
      ),
    );
  }
}

class _ProtocolCard extends StatelessWidget {
  const _ProtocolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.running,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool running;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.all(12),
      borderColor: running ? b.volt.fill : b.hairline,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: running ? b.volt.fill : b.neutralCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: running ? b.volt.ink : b.volt.fill),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: b.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
            child: Icon(Icons.play_arrow_rounded, size: 17, color: b.volt.ink),
          ),
        ],
      ),
    );
  }
}
