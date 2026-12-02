import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/blueprint.dart';
import '../core/plan.dart';
import '../core/sessions.dart';
import '../data/demos.dart';
import '../state/rest_timer.dart';
import '../state/workout_store.dart';
import '../theme/bento_palette.dart';
import 'bento_widgets.dart';
import 'demo_gif.dart';

/// Focused Obsidian Dark + Electric Volt active session view with set check-off,
/// auto rest countdown, and built-in cardio finisher step.
class ActiveWorkoutView extends StatelessWidget {
  const ActiveWorkoutView({
    super.key,
    required this.store,
    required this.restTimer,
    required this.demos,
    required this.onOpenDemo,
    required this.onOpenCardio,
    required this.onFinish,
  });

  final WorkoutStore store;
  final RestTimer restTimer;
  final DemoLibrary demos;
  final ValueChanged<WorkoutExercise> onOpenDemo;
  final ValueChanged<WorkoutExercise> onOpenCardio;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final session = store.session;
    final exercises = session.exercises;
    final b = BentoPalette.of(context);
    final t = context.text;
    const tabular = [FontFeature.tabularFigures()];

    final doneCount = store.current.clamp(0, exercises.length);
    final progress = exercises.isEmpty ? 0.0 : doneCount / exercises.length;

    return UiColumn(
      gap: UiSpace.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoCard(
          color: b.card,
          radius: BentoRadius.row,
          padding: const EdgeInsets.all(14),
          borderColor: b.hairline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.split.hasWeeklyCycle
                          ? 'W${session.week} · ${session.dayLabel} · ${session.title}'
                          : '${session.dayLabel} · ${session.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${store.totalCompletedSets}/${session.totalSets} sets',
                    style: t.labelMedium?.copyWith(
                      color: context.colors.isDark ? b.volt.fill : b.ink,
                      fontWeight: FontWeight.w800,
                      fontFeatures: tabular,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(BentoRadius.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: b.neutralCard,
                  color: b.volt.fill,
                ),
              ),
            ],
          ),
        ),

        AnimatedSwitcher(
          duration: context.motion(UiMotion.normal),
          child: restTimer.visible
              ? _RestBanner(key: const ValueKey('rest-active'), timer: restTimer)
              : const SizedBox.shrink(key: ValueKey('rest-empty')),
        ),

        if (store.allDone)
          _AllDoneCard(
            session: session,
            completedSets: store.totalCompletedSets,
            onBack: store.previous,
            onFinish: onFinish,
          )
        else
          _CurrentExerciseCard(
            session: session,
            index: store.current,
            setsDone: store.setsDoneFor(store.current),
            gif: exercises[store.current].isCardio
                ? null
                : demos.find(session.focus, exercises[store.current].name)?.gif,
            onToggleSet: (setNum) {
              final ex = exercises[store.current];
              final checked = store.toggleSet(store.current, setNum);
              if (checked && !ex.isCardio && ex.restSeconds > 0) {
                restTimer.start(ex.restSeconds, label: ex.name);
              }
            },
            onStartRest: () {
              final ex = exercises[store.current];
              if (ex.restSeconds > 0) restTimer.start(ex.restSeconds, label: ex.name);
            },
            onOpenCardio: () => onOpenCardio(exercises[store.current]),
            onComplete: () {
              restTimer.skip();
              store.completeCurrent();
            },
            onPrevious: store.current > 0
                ? () {
                    restTimer.skip();
                    store.previous();
                  }
                : null,
            onOpenDemo: () => onOpenDemo(exercises[store.current]),
          ),

        if (store.current == 0 && store.totalCompletedSets == 0) const _WarmUpCard(),

        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Queue',
                    style: t.titleMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '$doneCount/${exercises.length}',
                  style: t.labelMedium?.copyWith(color: b.inkMuted, fontFeatures: tabular),
                ),
              ],
            ),
            const SizedBox(height: 10),
            UiColumn(
              gap: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < exercises.length; i++)
                  _QueueRow(
                    index: i,
                    exercise: exercises[i],
                    setsDone: store.setsDoneFor(i),
                    thumb: exercises[i].isCardio ? null : demos.find(session.focus, exercises[i].name)?.gif,
                    isDone: i < store.current || (!exercises[i].isCardio && store.setsDoneFor(i) >= exercises[i].sets),
                    isCurrent: !store.allDone && i == store.current,
                    onSelect: () => store.goTo(i),
                    onOpenDemo: () => onOpenDemo(exercises[i]),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _RestBanner extends StatelessWidget {
  const _RestBanner({super.key, required this.timer});

  final RestTimer timer;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final done = timer.completed;
    const tabular = [FontFeature.tabularFigures()];

    return BentoCard(
      color: b.volt.fill,
      radius: 22,
      padding: const EdgeInsets.all(16),
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: b.volt.badge, shape: BoxShape.circle),
                child: Icon(done ? Icons.check_rounded : Icons.hourglass_bottom_rounded, color: b.volt.fill, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      done ? 'REST COMPLETE' : 'REST TIMER',
                      style: t.labelSmall?.copyWith(
                        color: b.volt.muted,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      done ? 'Go lift' : shortClock(timer.remaining),
                      style: t.headlineMedium?.copyWith(
                        color: b.volt.ink,
                        fontWeight: FontWeight.w800,
                        fontFeatures: tabular,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: b.volt.badge,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: timer.skip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      done ? 'Dismiss' : 'Skip',
                      style: t.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(BentoRadius.pill),
            child: LinearProgressIndicator(
              value: timer.progress,
              minHeight: 6,
              backgroundColor: b.volt.ink.withValues(alpha: 0.16),
              color: b.volt.ink,
            ),
          ),
          if (!done) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _RestAdjustPill(label: '-15s', onTap: () => timer.adjust(-15)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RestAdjustPill(label: '+15s', onTap: () => timer.adjust(15)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RestAdjustPill extends StatelessWidget {
  const _RestAdjustPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return Material(
      color: b.volt.ink.withValues(alpha: 0.12),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              style: context.text.labelLarge?.copyWith(
                color: b.volt.ink,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentExerciseCard extends StatelessWidget {
  const _CurrentExerciseCard({
    required this.session,
    required this.index,
    required this.setsDone,
    required this.gif,
    required this.onToggleSet,
    required this.onStartRest,
    required this.onOpenCardio,
    required this.onComplete,
    required this.onPrevious,
    required this.onOpenDemo,
  });

  final WorkoutSession session;
  final int index;
  final int setsDone;
  final String? gif;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onStartRest;
  final VoidCallback onOpenCardio;
  final VoidCallback onComplete;
  final VoidCallback? onPrevious;
  final VoidCallback onOpenDemo;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final ex = session.exercises[index];
    final isLast = index == session.exercises.length - 1;
    final allSetsChecked = setsDone >= ex.sets;
    const tabular = [FontFeature.tabularFigures()];

    return BentoCard(
      color: b.card,
      radius: BentoRadius.card,
      padding: const EdgeInsets.all(18),
      borderColor: b.hairline,
      child: UiColumn(
        gap: UiSpace.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (ex.isCardio) ...[
                _TagPill('CARDIO FINISHER', fill: b.volt.fill, fg: b.volt.ink),
                const SizedBox(width: 8),
              ] else if (ex.pair != null) ...[
                _TagPill('Superset ${ex.pair}', fill: b.volt.fill, fg: b.volt.ink),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  'EXERCISE ${index + 1} OF ${session.exercises.length}',
                  style: t.labelMedium?.copyWith(
                    color: context.colors.isDark ? b.volt.fill : b.ink,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              if (!ex.isCardio)
                BentoCircleButton(
                  Icons.info_outline_rounded,
                  tooltip: 'Form guide',
                  size: 38,
                  iconSize: 19,
                  fill: b.neutralCard,
                  onPressed: onOpenDemo,
                ),
            ],
          ),
          if (ex.isCardio)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: b.volt.fill, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Icon(Icons.directions_run_rounded, size: 54, color: b.volt.ink),
                  const SizedBox(height: 6),
                  Text(
                    '${ex.reps} · ${ex.rir}',
                    style: t.titleSmall?.copyWith(color: b.volt.ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  VoltPillButton(label: 'Open cardio timer', dark: true, onTap: onOpenCardio),
                ],
              ),
            )
          else if (gif != null)
            GestureDetector(
              onTap: onOpenDemo,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220, maxWidth: 340),
                  child: DemoGif(gif!, radius: BentoRadius.inner, semanticLabel: '${ex.name} demo'),
                ),
              ),
            ),
          Text(
            ex.name,
            style: t.headlineSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
          ),
          if (!ex.isCardio)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _TagPill(ex.setRepLabel, fill: b.volt.fill, fg: b.volt.ink),
                _TagPill(ex.rir, fill: b.neutralCard, fg: b.ink),
                _TagPill('Rest ${ex.displayRest}', fill: b.neutralCard, fg: b.inkMuted),
                if (ex.tempo != null) _TagPill('Tempo ${ex.tempo}', fill: b.neutralCard, fg: b.ink),
                if (ex.finisher != null) _TagPill(ex.finisher!, fill: b.volt.fill, fg: b.volt.ink),
              ],
            ),
          if (ex.cue.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: b.neutralCard, borderRadius: BorderRadius.circular(14)),
              child: Text(ex.cue, style: t.bodySmall?.copyWith(color: b.inkMuted)),
            ),

          if (!ex.isCardio)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tap sets to log & auto-start rest',
                        style: t.labelMedium?.copyWith(color: b.inkSubtle),
                      ),
                    ),
                    UiButton(
                      'Rest ${ex.displayRest}',
                      icon: Icons.timer_outlined,
                      size: UiSize.sm,
                      variant: UiButtonVariant.ghost,
                      onPressed: onStartRest,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var s = 1; s <= ex.sets; s++)
                      _SetPill(setNumber: s, checked: s <= setsDone, onTap: () => onToggleSet(s)),
                  ],
                ),
              ],
            ),

          Divider(height: 1, color: b.hairline),
          Row(
            children: [
              BentoCircleButton(
                Icons.undo_rounded,
                tooltip: 'Previous exercise',
                size: 46,
                iconSize: 20,
                fill: b.neutralCard,
                onPressed: onPrevious,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VoltPillButton(
                  label: isLast
                      ? 'Complete & finish'
                      : allSetsChecked
                      ? 'Next exercise'
                      : 'Complete exercise',
                  dark: false,
                  trailing: isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
                  onTap: onComplete,
                ),
              ),
            ],
          ),
          if (!isLast)
            Text(
              'Up next: ${session.exercises[index + 1].name}',
              style: t.bodySmall?.copyWith(color: b.inkSubtle),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.label, {required this.fill, required this.fg});

  final String label;
  final Color fill;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(BentoRadius.pill)),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SetPill extends StatelessWidget {
  const _SetPill({required this.setNumber, required this.checked, required this.onTap});

  final int setNumber;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return Semantics(
      button: true,
      selected: checked,
      label: 'Set $setNumber, ${checked ? 'completed' : 'not completed'}',
      child: Material(
        color: checked ? b.volt.fill : b.neutralCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 74, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: checked ? b.volt.ink : b.inkSubtle,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Set $setNumber',
                    style: context.text.labelLarge?.copyWith(
                      color: checked ? b.volt.ink : b.ink,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard({
    required this.session,
    required this.completedSets,
    required this.onBack,
    required this.onFinish,
  });

  final WorkoutSession session;
  final int completedSets;
  final VoidCallback onBack;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return BentoCard(
      color: b.volt.fill,
      radius: BentoRadius.card,
      padding: const EdgeInsets.all(24),
      glow: true,
      child: UiColumn(
        gap: UiSpace.md,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(color: b.volt.badge, shape: BoxShape.circle),
            child: Icon(Icons.emoji_events_rounded, size: 30, color: b.volt.fill),
          ),
          Text(
            'Session complete',
            style: t.headlineMedium?.copyWith(color: b.volt.ink, fontWeight: FontWeight.w800),
          ),
          Text(
            '$completedSets of ${session.totalSets} sets logged. Finish to save and export.',
            style: t.bodyMedium?.copyWith(color: b.volt.muted),
            textAlign: TextAlign.center,
          ),
          Row(
            children: [
              Expanded(
                child: UiButton('Back', variant: UiButtonVariant.outline, size: UiSize.lg, onPressed: onBack),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VoltPillButton(
                  label: 'Finish & save',
                  dark: true,
                  trailing: Icons.check_rounded,
                  onTap: onFinish,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WarmUpCard extends StatelessWidget {
  const _WarmUpCard();

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return UiAccordion(
      items: [
        UiAccordionItem(
          'Warm-up ramp (7 min)',
          subtitle: 'Light cardio + joint prep + 3 ramp sets',
          icon: Icons.whatshot_outlined,
          UiColumn(
            gap: UiSpace.xs,
            children: [
              for (var i = 0; i < warmUpChecklist.length; i++)
                UiRow(
                  gap: UiSpace.sm,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}.', style: t.labelMedium?.copyWith(color: b.volt.fill)),
                    Expanded(child: Text(warmUpChecklist[i], style: t.bodySmall)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.index,
    required this.exercise,
    required this.setsDone,
    required this.thumb,
    required this.isDone,
    required this.isCurrent,
    required this.onSelect,
    required this.onOpenDemo,
  });

  final int index;
  final WorkoutExercise exercise;
  final int setsDone;
  final String? thumb;
  final bool isDone;
  final bool isCurrent;
  final VoidCallback onSelect;
  final VoidCallback onOpenDemo;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final row = BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.all(10),
      borderColor: isCurrent ? b.volt.fill : b.hairline,
      onTap: onSelect,
      child: Row(
        children: [
          if (exercise.isCardio)
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: b.volt.fill, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.directions_run_rounded, color: b.volt.ink, size: 22),
            )
          else if (thumb != null)
            DemoGif(thumb!, size: 44, radius: 12)
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: b.neutralCard, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.fitness_center_rounded, color: b.inkMuted, size: 18),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(color: isCurrent ? b.volt.fill : b.ink, fontWeight: FontWeight.w700),
                ),
                Text(
                  exercise.isCardio
                      ? '${exercise.reps} · ${exercise.rir}'
                      : '${exercise.setRepLabel} · $setsDone/${exercise.sets} done',
                  style: t.bodySmall?.copyWith(color: b.inkMuted, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ],
            ),
          ),
          if (isDone)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, color: b.volt.ink, size: 17),
            )
          else
            BentoCircleButton(
              exercise.isCardio ? Icons.timer_outlined : Icons.play_arrow_rounded,
              tooltip: exercise.isCardio ? 'Cardio timer' : 'Exercise demo',
              size: 34,
              iconSize: 17,
              fill: b.neutralCard,
              onPressed: onOpenDemo,
            ),
        ],
      ),
    );
    return isDone && !isCurrent ? Opacity(opacity: 0.5, child: row) : row;
  }
}
