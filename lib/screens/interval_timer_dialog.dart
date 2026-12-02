import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/plan.dart';
import '../state/interval_timer.dart';
import '../state/live_status.dart';
import '../theme/bento_palette.dart';
import '../widgets/bento_widgets.dart';

/// Full-screen conditioning timer in Obsidian Dark + Electric Volt styling.
class IntervalTimerDialog extends StatelessWidget {
  const IntervalTimerDialog({super.key, required this.timer});

  final IntervalTimer timer;

  static Future<void> show(BuildContext context, IntervalTimer timer, LiveStatus live) async {
    live.dialogOpened();
    try {
      await Navigator.of(
        context,
      ).push<void>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => IntervalTimerDialog(timer: timer)));
    } finally {
      live.dialogClosed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final plan = timer.plan;
        return UiScaffold(
          backgroundColor: b.canvas,
          appBar: UiAppBar(
            backgroundColor: b.canvas,
            title: plan.title,
            subtitle: '${plan.badge} · ${plan.totalMinutes} min',
            leading: UiIconButton(
              Icons.close_rounded,
              tooltip: 'Close (the timer keeps running)',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          scrollable: true,
          maxWidth: 720,
          bottomBar: UiBottomBar(
            children: [
              if (timer.elapsed > 0)
                UiButton(
                  'Reset',
                  variant: UiButtonVariant.outline,
                  icon: Icons.replay_rounded,
                  size: UiSize.lg,
                  onPressed: timer.reset,
                ),
              UiButton(
                timer.running ? 'Pause' : (timer.elapsed > 0 && !timer.finished ? 'Resume' : 'Start'),
                icon: timer.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: UiSize.lg,
                onPressed: timer.toggle,
              ),
            ],
          ),
          body: _Body(timer: timer),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.timer});

  final IntervalTimer timer;

  @override
  Widget build(BuildContext context) {
    final plan = timer.plan;
    final seg = timer.segment;
    final next = timer.next;
    final countdown = timer.changeCountdown;
    final b = BentoPalette.of(context);
    final t = context.text;
    const tabular = [FontFeature.tabularFigures()];

    return UiColumn(
      gap: UiSpace.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoCard(
          color: b.volt.fill,
          radius: 26,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          glow: true,
          child: UiColumn(
            gap: UiSpace.md,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: b.volt.badge, borderRadius: BorderRadius.circular(BentoRadius.pill)),
                  child: Text(
                    timer.finished ? 'COMPLETE' : seg.label.toUpperCase(),
                    style: t.labelMedium?.copyWith(color: b.volt.fill, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                  ),
                ),
              ),
              SizedBox(
                height: 120,
                child: FittedBox(
                  child: Text(
                    timer.finished ? '0:00' : shortClock(timer.remaining),
                    style: t.displayLarge?.copyWith(
                      fontSize: 120,
                      height: 1,
                      color: b.volt.ink,
                      fontWeight: FontWeight.w800,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _BigStat(label: plan.primaryMetricLabel, value: seg.speed),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigStat(label: plan.secondaryMetricLabel, value: seg.incline),
                  ),
                ],
              ),
              Text(
                [
                  '${shortClock(timer.leftInSegment)} left in segment',
                  if (plan.mets.isNotEmpty) '${timer.calories} kcal',
                ].join(' · '),
                textAlign: TextAlign.center,
                style: t.titleMedium?.copyWith(color: b.volt.muted, fontWeight: FontWeight.w700, fontFeatures: tabular),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(BentoRadius.pill),
                child: LinearProgressIndicator(
                  value: timer.segmentProgress,
                  minHeight: 7,
                  backgroundColor: b.volt.ink.withValues(alpha: 0.16),
                  color: b.volt.ink,
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: context.motion(UiMotion.normal),
          child: countdown != null && next != null
              ? _ChangeAlert(
                  key: const ValueKey('change'),
                  seconds: countdown,
                  nextLabel: next.label,
                  primary: next.speed,
                  secondary: next.incline,
                )
              : next != null
              ? BentoCard(
                  key: const ValueKey('next'),
                  color: b.card,
                  radius: 20,
                  padding: const EdgeInsets.all(14),
                  borderColor: b.hairline,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
                        child: Icon(Icons.skip_next_rounded, size: 22, color: b.volt.ink),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Up next: ${next.label}',
                              style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                            ),
                            Text('${next.speed} · ${next.incline}', style: t.bodySmall?.copyWith(color: b.inkMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('none')),
        ),
        UiListGroup(
          header: 'Protocol segments',
          children: [
            for (var i = 0; i < plan.segments.length; i++)
              UiListTile(
                plan.segments[i].label,
                subtitle: '${plan.segments[i].speed} · ${plan.segments[i].incline}',
                value: plan.rangeLabel(i),
                selected: i == timer.index && timer.elapsed > 0,
              ),
          ],
        ),
      ],
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(color: b.volt.ink, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: b.volt.fill,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: FittedBox(
              child: Text(
                value,
                style: context.text.displaySmall?.copyWith(
                  fontSize: 40,
                  height: 1,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeAlert extends StatelessWidget {
  const _ChangeAlert({
    super.key,
    required this.seconds,
    required this.nextLabel,
    required this.primary,
    required this.secondary,
  });

  final int seconds;
  final String nextLabel;
  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return BentoCard(
      color: b.volt.fill,
      radius: 22,
      padding: const EdgeInsets.all(18),
      glow: true,
      child: Row(
        children: [
          Text(
            '$seconds',
            style: t.displayLarge?.copyWith(
              fontSize: 64,
              height: 1,
              color: b.volt.ink,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHANGE · ${nextLabel.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelLarge?.copyWith(color: b.volt.muted, letterSpacing: 1.0, fontWeight: FontWeight.w800),
                ),
                Text(
                  '$primary · $secondary',
                  maxLines: 2,
                  style: t.headlineSmall?.copyWith(color: b.volt.ink, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
