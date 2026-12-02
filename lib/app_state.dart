import 'core/intervals.dart';
import 'data/demos.dart';
import 'platform/platform_channel.dart';
import 'state/interval_timer.dart';
import 'state/rest_timer.dart';
import 'state/workout_store.dart';

/// Everything the screens need, created once in `main`.
class AppState {
  const AppState({
    required this.store,
    required this.demos,
    required this.restTimer,
    required this.cardioTimers,
    required this.platform,
  });

  final WorkoutStore store;
  final DemoLibrary demos;
  final RestTimer restTimer;

  /// All separated conditioning timers keyed by `IntervalPlan.id`.
  final Map<String, IntervalTimer> cardioTimers;
  final WorkoutPlatform platform;

  List<IntervalTimer> get allTimers => [
    for (final p in allCardioPlans)
      if (cardioTimers[p.id] != null) cardioTimers[p.id]!,
  ];

  IntervalTimer timerFor(String planId) => cardioTimers[planId] ?? allTimers.first;

  IntervalTimer? get activeCardioTimer =>
      allTimers.where((t) => t.running).firstOrNull ?? allTimers.where((t) => t.elapsed > 0 && !t.finished).firstOrNull;
}
