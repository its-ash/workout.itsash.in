import 'intervals.dart';
import 'sessions.dart';

/// Seconds of work per set, used for the session length estimate.
const workSecondsPerSet = 40;

/// Rough duration in seconds for one exercise (lifting or cardio finisher).
int estimateExerciseSeconds(WorkoutExercise ex) {
  if (ex.isCardio) {
    final plan = allCardioPlans.where((p) => p.id == ex.cardioPlanId).firstOrNull;
    return plan?.totalSeconds ?? 1200;
  }
  final work = ex.tempo != null ? 45 : workSecondsPerSet;
  return ex.sets * (work + ex.restSeconds);
}

/// Rough duration in minutes for a session (lifting + cardio finisher).
int estimateMinutes(WorkoutSession s) {
  final totalSeconds = s.exercises.fold<int>(0, (a, e) => a + estimateExerciseSeconds(e));
  return (totalSeconds / 60).round();
}

/// Rough lifting-only duration in minutes.
int estimateLiftingMinutes(WorkoutSession s) {
  final liftingSeconds = s.exercises.where((e) => !e.isCardio).fold<int>(0, (a, e) => a + estimateExerciseSeconds(e));
  return ((liftingSeconds + 300) / 60).round();
}

/// Compact summary string, e.g. `21 sets · 7 moves · ~58 min`.
String sessionMeta(WorkoutSession s) =>
    '${s.totalSets} sets · ${s.exercises.length} moves · ~${estimateMinutes(s)} min';

/// `05:07`, or `1:02:09` past an hour.
String clockLabel(int secs) {
  final clamped = secs < 0 ? 0 : secs;
  String pad(int n) => n.toString().padLeft(2, '0');
  final h = clamped ~/ 3600, m = (clamped % 3600) ~/ 60, s = clamped % 60;
  return h > 0 ? '$h:${pad(m)}:${pad(s)}' : '${pad(m)}:${pad(s)}';
}

/// `4:05` (minutes not padded), for countdowns.
String shortClock(int secs) {
  final clamped = secs < 0 ? 0 : secs;
  return '${clamped ~/ 60}:${(clamped % 60).toString().padLeft(2, '0')}';
}

/// Group of exercises for rendering: either a single straight-set exercise or
/// a paired Week 3 antagonist superset (`A1` + `A2`, etc.).
class ExerciseBlock {
  const ExerciseBlock({required this.indices, this.pairGroup});

  final List<int> indices;
  final String? pairGroup;

  bool get isSuperset => pairGroup != null && indices.length > 1;
}

/// Groups consecutive exercises that share a superset letter (`A`, `B`, `C`, `D`).
List<ExerciseBlock> groupExerciseBlocks(List<WorkoutExercise> exercises) {
  final blocks = <ExerciseBlock>[];
  var i = 0;
  while (i < exercises.length) {
    final group = exercises[i].pairGroup;
    if (group != null && i + 1 < exercises.length && exercises[i + 1].pairGroup == group) {
      final indices = <int>[i];
      var j = i + 1;
      while (j < exercises.length && exercises[j].pairGroup == group) {
        indices.add(j);
        j++;
      }
      blocks.add(ExerciseBlock(indices: indices, pairGroup: group));
      i = j;
    } else {
      blocks.add(ExerciseBlock(indices: [i]));
      i++;
    }
  }
  return blocks;
}
