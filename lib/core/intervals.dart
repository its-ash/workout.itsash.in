/// Evidence-based separated conditioning and treadmill interval plans.
library;

class IntervalSegment {
  const IntervalSegment(this.label, this.speed, this.incline, this.seconds);

  final String label;
  final String speed;
  final String incline;
  final int seconds;
}

class IntervalPlan {
  const IntervalPlan({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.segments,
    this.mets = const {},
    this.primaryMetricLabel = 'SPEED',
    this.secondaryMetricLabel = 'INCLINE',
    this.dayHint,
  });

  /// Also the storage key of the timer anchor.
  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final List<IntervalSegment> segments;

  /// MET value per speed/effort label, for the calorie estimate. Empty hides calories.
  final Map<String, double> mets;
  final String primaryMetricLabel;
  final String secondaryMetricLabel;
  final String? dayHint;

  int get totalSeconds => segments.fold(0, (a, s) => a + s.seconds);
  int get totalMinutes => (totalSeconds / 60).round();

  /// Start second of segment [i].
  int startOf(int i) => segments.take(i).fold(0, (a, s) => a + s.seconds);

  /// `0:00-2:00`.
  String rangeLabel(int i) => '${_mmss(startOf(i))}-${_mmss(startOf(i) + segments[i].seconds)}';

  /// Index of the segment that is running at [elapsed] seconds.
  int indexAt(int elapsed) {
    var acc = 0;
    for (var i = 0; i < segments.length; i++) {
      acc += segments[i].seconds;
      if (elapsed < acc) return i;
    }
    return segments.length - 1;
  }

  /// Seconds until the current segment ends.
  int leftInSegment(int elapsed) {
    final i = indexAt(elapsed);
    return (startOf(i) + segments[i].seconds - elapsed).clamp(0, segments[i].seconds);
  }

  /// 0..1 through the current segment.
  double segmentProgress(int elapsed) {
    final i = indexAt(elapsed);
    final within = (elapsed - startOf(i)).clamp(0, segments[i].seconds);
    return within / segments[i].seconds;
  }

  /// 0..1 through the whole session.
  double totalProgress(int elapsed) => totalSeconds == 0 ? 0 : (elapsed / totalSeconds).clamp(0.0, 1.0);

  /// Calories so far: MET x 3.5 x kg / 200 per minute.
  int calories(int elapsed, {double bodyKg = 70}) {
    var cal = 0.0;
    final cur = indexAt(elapsed);
    for (var i = 0; i <= cur; i++) {
      final seg = segments[i];
      final met = mets[seg.speed] ?? 3.5;
      final secs = i == cur ? (elapsed - startOf(i)).clamp(0, seg.seconds) : seg.seconds;
      cal += (met * 3.5 * bodyKg / 200) * (secs / 60);
    }
    return cal.round();
  }

  static String _mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Wed Cardio 1: 12-3-30 Low-Impact Incline Walk (~308 kcal, ~41% fat oxidation).
const inclineWalk12330Plan = IntervalPlan(
  id: 'incline_12330',
  title: '12-3-30 Incline Walk',
  subtitle: 'Upright posture without holding handrails · ~41% fat oxidation',
  badge: 'Wed · MICT',
  dayHint: 'Wednesday',
  mets: {'2.5 mph': 3.3, '3.0 mph': 8.6},
  segments: [
    IntervalSegment('Warm-Up Walk', '2.5 mph', '4%', 120),
    IntervalSegment('Incline Climb · Block 1', '3.0 mph', '12%', 600),
    IntervalSegment('Incline Climb · Block 2', '3.0 mph', '12%', 600),
    IntervalSegment('Incline Climb · Block 3', '3.0 mph', '12%', 360),
    IntervalSegment('Cool-Down Walk', '2.5 mph', '2%', 120),
  ],
);

/// Sat Cardio 2: Brief Low-Impact HIIT (Stationary Bike or Rower).
const hiitCardioPlan = IntervalPlan(
  id: 'hiit_erg',
  title: 'Low-Impact HIIT Intervals',
  subtitle: '8 rounds × 30s hard / 60s easy on bike or rower · VO2max boost',
  badge: 'Sat · HIIT',
  dayHint: 'Saturday',
  primaryMetricLabel: 'EFFORT',
  secondaryMetricLabel: 'TARGET',
  mets: {'Easy Spin': 4.5, 'Hard Effort': 10.5},
  segments: [
    IntervalSegment('Warm-Up Spin', 'Easy Spin', 'RPE 4', 120),
    IntervalSegment('Interval 1 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 1', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 2 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 2', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 3 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 3', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 4 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 4', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 5 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 5', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 6 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 6', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 7 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 7', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Interval 8 · Hard', 'Hard Effort', '≥85% HR', 30),
    IntervalSegment('Recovery 8', 'Easy Spin', 'RPE 4', 60),
    IntervalSegment('Cool-Down Spin', 'Easy Spin', 'RPE 3', 60),
  ],
);

/// Moderate Zone 2 incline walk for active recovery or Saturday alternative.
const zone2WalkPlan = IntervalPlan(
  id: 'zone2_walk',
  title: 'Zone 2 Incline Walk',
  subtitle: 'Conversational aerobic pace · supports active leg recovery',
  badge: 'Zone 2 · MICT',
  mets: {'2.5 mph': 3.3, '2.8 mph': 4.5, '3.0 mph': 6.4},
  segments: [
    IntervalSegment('Warm-Up Walk', '2.8 mph', '4%', 180),
    IntervalSegment('Zone 2 Steady · Half 1', '3.0 mph', '8%', 900),
    IntervalSegment('Zone 2 Steady · Half 2', '3.0 mph', '8%', 840),
    IntervalSegment('Cool-Down Walk', '2.5 mph', '2%', 180),
  ],
);

/// 20 min interval walking: 5 x (90 s low, 90 s high).
const intervalWalkPlan = IntervalPlan(
  id: 'treadmill',
  title: 'Interval Walking',
  subtitle: '5 rounds × 90s easy / 90s brisk walking',
  badge: '20 min · Walk',
  mets: {'4.5 km/h': 3.0, '6.5 km/h': 4.3},
  segments: [
    IntervalSegment('Warm-Up Walk', '4.5 km/h', '1%', 120),
    IntervalSegment('Low 1', '4.5 km/h', '1%', 90),
    IntervalSegment('High 1', '6.5 km/h', '1%', 90),
    IntervalSegment('Low 2', '4.5 km/h', '1%', 90),
    IntervalSegment('High 2', '6.5 km/h', '1%', 90),
    IntervalSegment('Low 3', '4.5 km/h', '1%', 90),
    IntervalSegment('High 3', '6.5 km/h', '1%', 90),
    IntervalSegment('Low 4', '4.5 km/h', '1%', 90),
    IntervalSegment('High 4', '6.5 km/h', '1%', 90),
    IntervalSegment('Low 5', '4.5 km/h', '1%', 90),
    IntervalSegment('High 5', '6.5 km/h', '1%', 90),
    IntervalSegment('Cool-Down Walk', '4.5 km/h', '1%', 180),
  ],
);

/// 20 min weight-bearing incline run HIIT (large fat-mass reduction SMD 0.82–0.85).
const inclineRunHiitPlan = IntervalPlan(
  id: 'incline_run_hiit',
  title: 'Incline Run HIIT',
  subtitle: '8 rounds × 45s incline run / 60s brisk walk · high fat-loss output',
  badge: '20 min · Run HIIT',
  dayHint: 'Tuesday',
  mets: {'3.0 mph': 3.3, '3.2 mph': 3.8, '3.5 mph': 4.3, '6.5 mph': 12.2},
  segments: [
    IntervalSegment('Warm-Up Walk', '3.5 mph', '2%', 180),
    IntervalSegment('Run Interval 1', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 1', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 2', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 2', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 3', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 3', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 4', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 4', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 5', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 5', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 6', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 6', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 7', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 7', '3.2 mph', '2%', 60),
    IntervalSegment('Run Interval 8', '6.5 mph', '5%', 45),
    IntervalSegment('Recovery Walk 8', '3.2 mph', '2%', 60),
    IntervalSegment('Cool-Down Walk', '3.0 mph', '1%', 180),
  ],
);

/// 10 min quick run/walk conditioning option (separated from lifting).
const runWalkPlan = IntervalPlan(
  id: 'run_walk',
  title: 'Run/Walk Intervals',
  subtitle: '3 progressive 60s run intervals with incline recovery walks',
  badge: '10 min · Quick',
  mets: {'3.0 mph': 3.3, '3.5 mph': 4.3, '6.0 mph': 9.8, '6.5 mph': 10.5, '7.0 mph': 11.0},
  segments: [
    IntervalSegment('Warm-Up Walk', '3.5 mph', '2%', 120),
    IntervalSegment('Run Interval 1', '6.0 mph', '1%', 60),
    IntervalSegment('Recovery Walk', '3.5 mph', '4%', 90),
    IntervalSegment('Run Interval 2', '6.5 mph', '1%', 60),
    IntervalSegment('Recovery Walk', '3.5 mph', '4%', 90),
    IntervalSegment('Run Interval 3', '7.0 mph', '1%', 60),
    IntervalSegment('Cool-Down Walk', '3.0 mph', '2%', 120),
  ],
);

const allCardioPlans = <IntervalPlan>[
  inclineWalk12330Plan,
  inclineRunHiitPlan,
  hiitCardioPlan,
  zone2WalkPlan,
  intervalWalkPlan,
  runWalkPlan,
];
