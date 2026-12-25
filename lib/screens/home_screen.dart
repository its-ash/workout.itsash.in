import '../platform/health.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:theme/theme.dart';

import '../app_state.dart';
import '../core/blueprint.dart';
import '../core/plan.dart';
import '../core/sessions.dart';
import '../state/interval_timer.dart';
import '../state/live_status.dart';
import '../theme/bento_palette.dart';
import '../widgets/active_workout_view.dart';
import '../widgets/bento_widgets.dart';
import '../widgets/blueprint_tab.dart';
import '../widgets/cardio_tab.dart';
import '../widgets/demo_gif.dart';
import '../widgets/session_summary_card.dart';
import 'exercise_sheet.dart';
import 'interval_timer_dialog.dart';
import 'session_complete_sheet.dart';
import 'settings_screen.dart';
import 'stretching_sheet.dart';

/// Obsidian dark + Electric Volt workout hub with exit confirmation popup,
/// peekable horizontal workout plan carousel, and clean exercise rows.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  AppState get _s => widget.state;
  late final LiveStatus _live;
  int _tab = 0;
  bool _exitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _live = LiveStatus(store: _s.store, timers: _s.allTimers, platform: _s.platform);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _live.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _s.restTimer.sync();
      for (final t in _s.allTimers) {
        t.sync();
      }
      _live.resend();
    }
  }

  void _openTimer(IntervalTimer timer) => IntervalTimerDialog.show(context, timer, _live);

  void _openCardioForExercise(WorkoutExercise exercise) {
    final id = exercise.cardioPlanId;
    if (id == null) return;
    _openTimer(_s.timerFor(id));
  }

  Future<void> _confirmExit() async {
    if (_exitDialogOpen || !mounted) return;
    _exitDialogOpen = true;
    try {
      final running = _s.store.isActive || (_s.activeCardioTimer?.running ?? false);
      final exit = await UiDialog.show<bool>(
        context,
        title: 'Exit Workout?',
        message: running
            ? 'Your active timer will keep counting in the background.'
            : 'Are you sure you want to close the app?',
        icon: Icons.exit_to_app_rounded,
        actions: const [UiDialogAction('Stay', value: false), UiDialogAction('Exit', value: true, destructive: true)],
      );
      if (exit == true) {
        await SystemNavigator.pop();
      }
    } finally {
      _exitDialogOpen = false;
    }
  }

  Future<void> _openSplitPicker() async {
    if (_s.store.isActive) return;
    final profile = _s.store.profile;
    final picked = await UiSheet.show<SplitKind>(
      context,
      title: 'Choose training split',
      subtitle: profile.isFemale
          ? 'Glute triad, bone-density loading & posture-optimized splits.'
          : 'Upper-chest contouring & systemic fat-loss weekly splits.',
      child: UiChoiceCards<SplitKind>(
        value: _s.store.split,
        options: [
          for (final s in SplitKind.values)
            UiChoice(
              s,
              s.labelFor(profile),
              description: s.subtitleFor(profile),
              trailing: '${s.liftingDays}d/wk',
              icon: switch (s) {
                SplitKind.upperLower4 => Icons.star_rounded,
                SplitKind.targeted4 => profile.isFemale ? Icons.auto_awesome_rounded : Icons.track_changes_rounded,
                _ => Icons.calendar_view_week_rounded,
              },
            ),
        ],
        onChanged: (v) => Navigator.of(context).pop(v),
      ),
    );
    if (picked != null) _s.store.selectSplit(picked);
  }

  Future<void> _stop() async {
    final store = _s.store;
    final choice = await UiDialog.show<String>(
      context,
      title: 'Finish workout session?',
      message:
          'Elapsed: ${clockLabel(store.elapsed)} · ${store.totalCompletedSets}/${store.session.totalSets} sets logged',
      icon: Icons.stop_circle_outlined,
      actions: const [
        UiDialogAction('Cancel', value: 'cancel'),
        UiDialogAction('Stop', value: 'stop'),
        UiDialogAction('Stop & export to Calendar', value: 'export', primary: true),
      ],
    );
    if (choice == null || choice == 'cancel') return;
    _s.restTimer.skip();
    final session = store.session;
    final notes = [
      for (final (i, exercise) in session.exercises.indexed)
        if (store.setsDoneFor(i) > 0) '${exercise.name}: ${store.setsDoneFor(i)} sets',
    ].join('\n');
    final times = store.stop();
    if (times != null && (times.completedSets > 0 || times.end.difference(times.begin).inSeconds >= 60)) {
      saveExercise(session.title, times.begin, times.end, notes: notes).then((message) {
        if (mounted && message != null) UiToast.show(context, message);
      });
    }
    if (choice != 'export' || times == null || !mounted) return;
    await SessionCompleteSheet.show(
      context,
      SessionSummary(session: session, begin: times.begin, end: times.end, completedSets: times.completedSets),
      _s.platform,
    );
  }

  void _openDemo(WorkoutExercise exercise) {
    if (exercise.isCardio) {
      _openCardioForExercise(exercise);
      return;
    }
    final demo = _s.demos.find(_s.store.session.focus, exercise.name);
    if (demo == null) return;
    ExerciseSheet.show(context, exercise: exercise, demo: demo, attribution: _s.demos.attribution);
  }

  @override
  Widget build(BuildContext context) {
    final store = _s.store;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: ListenableBuilder(
        listenable: Listenable.merge([store, _s.restTimer, ..._s.allTimers]),
        builder: (context, _) {
          final b = BentoPalette.of(context);
          final profile = store.profile;
          final session = store.session;
          final active = store.isActive;
          final cardioTimer = _s.activeCardioTimer;
          final tabIndex = active ? 0 : _tab;

          final headerTitle = switch (tabIndex) {
            1 => 'Cardio',
            2 => 'Plan',
            _ => 'Workout',
          };
          final headerSubtitle = switch (tabIndex) {
            1 => profile.isFemale ? 'Low-impact conditioning & mobility' : 'Fat-loss conditioning & mobility',
            2 => '${store.split.labelFor(profile)} · Blueprint',
            _ =>
              store.split.hasWeeklyCycle
                  ? '${store.split.shortLabelFor(profile)} · W${store.week} ${cycleWeekOf(store.week, profile: profile).shortName}'
                  : store.split.labelFor(profile),
          };

          return Scaffold(
            backgroundColor: b.canvas,
            bottomNavigationBar: active
                ? UiBottomBar(
                    children: [
                      UiButton(
                        clockLabel(store.elapsed),
                        icon: Icons.timer_outlined,
                        size: UiSize.lg,
                        variant: UiButtonVariant.soft,
                        onPressed: () {},
                      ),
                      UiButton(
                        'Stop',
                        icon: Icons.stop_rounded,
                        size: UiSize.lg,
                        variant: UiButtonVariant.danger,
                        onPressed: _stop,
                      ),
                    ],
                  )
                : VoltBottomNav(
                    index: _tab,
                    cardioActive: cardioTimer?.running ?? false,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
            body: SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    child: UiColumn(
                      gap: UiSpace.lg,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _VoltHeader(
                          title: headerTitle,
                          subtitle: headerSubtitle,
                          active: active,
                          onOpenSplitPicker: _openSplitPicker,
                          onOpenSettings: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SettingsScreen(store: store, demos: _s.demos),
                            ),
                          ),
                        ),
                        if (cardioTimer != null)
                          UiPromoBanner(
                            title: '${cardioTimer.plan.title} · ${shortClock(cardioTimer.remaining)}',
                            subtitle: cardioTimer.running
                                ? '${cardioTimer.segment.speed} · ${cardioTimer.segment.incline}'
                                : 'Paused · tap to resume',
                            icon: cardioTimer.running ? Icons.directions_run_rounded : Icons.pause_rounded,
                            onTap: () => _openTimer(cardioTimer),
                          ),
                        if (active)
                          ActiveWorkoutView(
                            store: store,
                            restTimer: _s.restTimer,
                            demos: _s.demos,
                            onOpenDemo: _openDemo,
                            onOpenCardio: _openCardioForExercise,
                            onFinish: _stop,
                          )
                        else if (tabIndex == 1)
                          CardioTab(
                            state: _s,
                            onOpenTimer: _openTimer,
                            onOpenStretches: () => StretchingSheet.show(context),
                          )
                        else if (tabIndex == 2)
                          BlueprintTab(
                            state: _s,
                            onSelectDayCode: (dayCode) {
                              store.selectDayCode(dayCode);
                              setState(() => _tab = 0);
                            },
                            onSelectWeek: (w) {
                              store.selectWeek(w);
                              setState(() => _tab = 0);
                            },
                            onOpenCardio: _openTimer,
                            onOpenSplitPicker: _openSplitPicker,
                          )
                        else
                          _VoltHomeBody(state: _s, session: session, onStart: store.start, onOpenDemo: _openDemo),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VoltHeader extends StatelessWidget {
  const _VoltHeader({
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onOpenSplitPicker,
    required this.onOpenSettings,
  });

  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onOpenSplitPicker;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.headlineMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800, height: 1.1),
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
        if (!active) ...[
          const SizedBox(width: 8),
          BentoCircleButton(
            Icons.tune_rounded,
            tooltip: 'Switch split',
            size: 40,
            iconSize: 20,
            fill: b.volt.fill,
            iconColor: b.volt.ink,
            bordered: false,
            onPressed: onOpenSplitPicker,
          ),
        ],
        const SizedBox(width: 8),
        BentoCircleButton(
          Icons.settings_outlined,
          tooltip: 'Settings',
          size: 40,
          iconSize: 20,
          onPressed: onOpenSettings,
        ),
      ],
    );
  }
}

/// Simple, low-data Train screen: compact week pills, iconic horizontal Volt +
/// dark peeking Workout Plan carousel, and clean dark Exercise rows.
class _VoltHomeBody extends StatelessWidget {
  const _VoltHomeBody({required this.state, required this.session, required this.onStart, required this.onOpenDemo});

  final AppState state;
  final WorkoutSession session;
  final VoidCallback onStart;
  final ValueChanged<WorkoutExercise> onOpenDemo;

  @override
  Widget build(BuildContext context) {
    final store = state.store;
    final b = BentoPalette.of(context);
    final t = context.text;
    final weekDays = store.currentWeekSessions;

    return UiColumn(
      gap: UiSpace.lg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (store.split.hasWeeklyCycle)
          UiChipGroup(
            scrollable: true,
            spacing: 8,
            children: [
              for (final w in cycleWeeksFor(store.profile))
                _VoltWeekPill(
                  label: '${w.code} · ${w.shortName}',
                  selected: store.week == w.number,
                  onTap: () => store.selectWeek(w.number),
                ),
            ],
          ),

        // Iconic horizontal Volt + peeking dark Workout Plan carousel (Screen 2)
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: weekDays.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, i) {
              final day = weekDays[i];
              final selected = day.id == session.id;
              return SizedBox(
                width: 248,
                child: _WorkoutCarouselCard(
                  session: day,
                  selected: selected,
                  completed: store.isSessionCompleted(day.id),
                  onSelect: () => store.selectSession(day.id),
                  onStart: () {
                    if (!selected) store.selectSession(day.id);
                    onStart();
                  },
                ),
              );
            },
          ),
        ),

        // Clean dark Exercise rows with signature Volt circular badges (Screen 3)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Exercises',
                    style: t.titleMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '${session.dayLabel} · ${session.exercises.length} moves',
                  style: t.labelMedium?.copyWith(
                    color: context.colors.isDark ? b.volt.fill : b.inkMuted,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            UiColumn(
              gap: 10,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < session.exercises.length; i++)
                  _VoltExerciseRow(
                    index: i,
                    exercise: session.exercises[i],
                    thumb: session.exercises[i].isCardio
                        ? null
                        : state.demos.find(session.focus, session.exercises[i].name)?.gif,
                    onTap: () => onOpenDemo(session.exercises[i]),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _VoltWeekPill extends StatelessWidget {
  const _VoltWeekPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    return Material(
      color: selected ? b.volt.fill : b.card,
      shape: StadiumBorder(side: BorderSide(color: selected ? Colors.transparent : b.hairline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: selected ? b.volt.ink : b.inkMuted,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Active Electric Volt hero card (`Upper A` + `Start Workout ->`) or peeking
/// matte dark sibling card directly mirroring Screen 2 of the reference.
class _WorkoutCarouselCard extends StatelessWidget {
  const _WorkoutCarouselCard({
    required this.session,
    required this.selected,
    required this.completed,
    required this.onSelect,
    required this.onStart,
  });

  final WorkoutSession session;
  final bool selected;
  final bool completed;
  final VoidCallback onSelect;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final fg = selected ? b.volt.ink : b.ink;
    final muted = selected ? b.volt.muted : b.inkMuted;

    return BentoCard(
      color: selected ? b.volt.fill : b.card,
      radius: 26,
      padding: const EdgeInsets.all(18),
      borderColor: selected ? null : b.hairline,
      glow: selected,
      onTap: selected ? null : onSelect,
      semanticLabel: '${session.dayLabel}, ${session.title}',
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
                      'Workout Plan · ${session.weekday}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelMedium?.copyWith(color: muted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      session.dayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.headlineSmall?.copyWith(color: fg, fontWeight: FontWeight.w800, height: 1.1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: muted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? Colors.white.withValues(alpha: 0.42) : b.neutralCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  completed ? Icons.check_rounded : Icons.fitness_center_rounded,
                  size: 20,
                  color: selected ? b.volt.ink : b.volt.fill,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${session.exercises.length} Exercises · ~${estimateMinutes(session)} min',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.labelMedium?.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          VoltPillButton(
            label: selected ? (completed ? 'Repeat Workout' : 'Start Workout') : 'Select Day',
            dark: selected,
            onTap: selected ? onStart : onSelect,
          ),
        ],
      ),
    );
  }
}

class _VoltExerciseRow extends StatelessWidget {
  const _VoltExerciseRow({required this.index, required this.exercise, required this.thumb, required this.onTap});

  final int index;
  final WorkoutExercise exercise;
  final String? thumb;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    const tabular = [FontFeature.tabularFigures()];

    final subtitle = exercise.isCardio
        ? '${exercise.reps} · ${exercise.rir}'
        : [
            if (exercise.pair != null) 'Superset ${exercise.pair}',
            exercise.setRepLabel,
            exercise.rir,
            exercise.displayRest,
            if (exercise.finisher != null) exercise.finisher!,
          ].join(' · ');

    return BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.all(12),
      borderColor: b.hairline,
      onTap: onTap,
      semanticLabel: '${exercise.name}, $subtitle',
      child: Row(
        children: [
          if (exercise.isCardio)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: b.volt.fill, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.directions_run_rounded, color: b.volt.ink, size: 26),
            )
          else if (thumb != null)
            DemoGif(thumb!, size: 52, radius: 14)
          else
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: b.neutralCard, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.fitness_center_rounded, color: b.inkMuted, size: 22),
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
                  style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: b.inkMuted, fontFeatures: tabular),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
            child: Icon(
              exercise.isCardio ? Icons.timer_outlined : Icons.play_arrow_rounded,
              size: 17,
              color: b.volt.ink,
            ),
          ),
        ],
      ),
    );
  }
}
