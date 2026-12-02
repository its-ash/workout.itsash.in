/// Science-backed blueprint metadata: 4-week progressive cycle + deload,
/// 7-day master schedules, weekly fractional volume targets, and recomposition
/// guardrails.
library;

import 'sessions.dart';

class CycleWeek {
  const CycleWeek({
    required this.number,
    required this.code,
    required this.shortName,
    required this.title,
    required this.repScheme,
    required this.restScheme,
    required this.objective,
    required this.plannedSets,
    this.tempo,
    this.isDeload = false,
  });

  final int number;
  final String code;
  final String shortName;
  final String title;
  final String repScheme;
  final String restScheme;
  final String objective;
  final int plannedSets;
  final String? tempo;
  final bool isDeload;
}

const cycleWeeks = <CycleWeek>[
  CycleWeek(
    number: 1,
    code: 'W1',
    shortName: 'Foundation',
    title: 'Controlled Full-ROM Foundation',
    repScheme: 'Compounds 8–10 (2 RIR) · Acc 10–15 (1–2 RIR)',
    restScheme: 'Compounds 2 min · Acc 90s',
    objective: 'Groove deep-stretch mechanics, establish baseline volume, and set reference weights.',
    plannedSets: 85,
    tempo: '3-1-1-0',
  ),
  CycleWeek(
    number: 2,
    code: 'W2',
    shortName: 'Heavy',
    title: 'Heavy Mechanical Tension',
    repScheme: 'Primaries 5–8 (1–2 RIR) · Acc 8–12 (1 RIR)',
    restScheme: 'Primaries 2.5–3 min · Acc 90–120s',
    objective: 'Recruit high-threshold motor units at ≥80% 1RM to protect maximal strength while dieting.',
    plannedSets: 85,
  ),
  CycleWeek(
    number: 3,
    code: 'W3',
    shortName: 'Supersets',
    title: 'Antagonist Supersets',
    repScheme: 'Paired lifts 10–15 (1 RIR) · Core/Calves 12–15',
    restScheme: '60s after Move 1 · 90s after Move 2',
    objective: 'Boost rep output and metabolic density while trimming session length 25–35%.',
    plannedSets: 88,
  ),
  CycleWeek(
    number: 4,
    code: 'W4',
    shortName: 'Peak',
    title: 'Peak Intensification & Stretch Finishers',
    repScheme: 'Compounds 6–10 (1 RIR) · Iso 10–15 (0 RIR + Finisher)',
    restScheme: 'Compounds 2–2.5 min · Iso 90s',
    objective: 'Deliver peak overload via final-set drop sets, rest-pause, and lengthened partials.',
    plannedSets: 85,
  ),
  CycleWeek(
    number: 5,
    code: 'W5',
    shortName: 'Deload',
    title: 'Structured Recovery Deload',
    repScheme: 'Week 1 lifts · ~50% sets · 3–4 RIR',
    restScheme: '90–120s · 90–100% normal weight',
    objective: 'Clear joint and CNS fatigue at maintenance calories before starting Cycle 2 heavier.',
    plannedSets: 50,
    isDeload: true,
  ),
];

CycleWeek cycleWeekOf(int week) => cycleWeeks.firstWhere((w) => w.number == week, orElse: () => cycleWeeks.first);

enum ScheduleKind { lift, cardio, rest }

class WeeklyScheduleDay {
  const WeeklyScheduleDay({
    required this.weekdayNumber,
    required this.weekday,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.dayCode,
    this.cardioPlanId,
  });

  final int weekdayNumber;
  final String weekday;
  final ScheduleKind kind;
  final String title;
  final String subtitle;
  final String duration;
  final String? dayCode;
  final String? cardioPlanId;
}

List<WeeklyScheduleDay> scheduleForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Upper A',
      subtitle: 'Incline push + vertical pull priority',
      duration: '55–65 min',
      dayCode: 'upper-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Lower A',
      subtitle: 'Heavy squat + hip hinge while fresh',
      duration: '55–65 min',
      dayCode: 'lower-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk (MICT)',
      subtitle: '12% grade, 3.0 mph · ~308 kcal · zero lifting interference',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Upper B',
      subtitle: '72h restored · horizontal row + delts',
      duration: '55–65 min',
      dayCode: 'upper-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Lower B',
      subtitle: 'Hip thrust + lower spinal-load quads',
      duration: '55–65 min',
      dayCode: 'lower-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.cardio,
      title: 'Low-Impact HIIT Intervals',
      subtitle: '8 × 30s hard / 60s easy on bike or rower',
      duration: '15 min',
      cardioPlanId: 'hiit_erg',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '8k–10k casual steps, light mobility, 7–9h sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.fullBody3 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Full-Body A',
      subtitle: 'Squat, incline press, pulldown, calves',
      duration: '55–65 min',
      dayCode: 'fb-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk',
      subtitle: 'Low-impact steady-state fat oxidation',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.lift,
      title: 'Full-Body B',
      subtitle: 'RDL, flat DB press, row, split squat',
      duration: '55–65 min',
      dayCode: 'fb-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.cardio,
      title: 'Zone 2 Incline Walk',
      subtitle: 'Active recovery aerobic base',
      duration: '35 min',
      cardioPlanId: 'zone2_walk',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Full-Body C',
      subtitle: 'Leg press, overhead press, hip thrust, arms',
      duration: '55–65 min',
      dayCode: 'fb-c',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.cardio,
      title: 'Low-Impact HIIT Intervals',
      subtitle: 'VO2max and weekly calorie expansion',
      duration: '15 min',
      cardioPlanId: 'hiit_erg',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '8k–10k casual steps, light mobility, sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.hybridUlppl5 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Upper',
      subtitle: 'Heavy incline, rows, and long-length arms',
      duration: '55–65 min',
      dayCode: 'upper',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Lower',
      subtitle: 'Deep squat, RDL, quad/hamstring coverage',
      duration: '55–65 min',
      dayCode: 'lower',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: 'Rest or 12-3-30 Walk',
      subtitle: 'Optional low-impact MICT mid-week recovery',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Push',
      subtitle: 'Dips, overhead press, fly, lateral delts, triceps',
      duration: '50–60 min',
      dayCode: 'push',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Pull',
      subtitle: 'Pull-ups, rows, rear delts, preacher & hammer curls',
      duration: '50–60 min',
      dayCode: 'pull',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Legs',
      subtitle: 'Hip thrust, hack squat, split squat, core',
      duration: '55–65 min',
      dayCode: 'legs',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '8k–10k steps, stretching, 7–9h sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.ppl6 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Push A',
      subtitle: 'Incline & flat chest, side delts, overhead triceps',
      duration: '45–55 min',
      dayCode: 'push-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Pull A',
      subtitle: 'Vertical pull, rows, rear delts, incline curl',
      duration: '45–55 min',
      dayCode: 'pull-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.lift,
      title: 'Legs A',
      subtitle: 'Back squat, RDL, split squat, calves & core',
      duration: '50–60 min',
      dayCode: 'legs-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Push B',
      subtitle: 'Overhead press, dips, cable fly, triceps',
      duration: '45–55 min',
      dayCode: 'push-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Pull B',
      subtitle: 'Pull-ups, plate row, face pulls, preacher & hammer',
      duration: '45–55 min',
      dayCode: 'pull-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Legs B',
      subtitle: 'Hip thrust, hack squat, leg extension, calves',
      duration: '50–60 min',
      dayCode: 'legs-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '8k–10k casual steps, mobility, sleep',
      duration: 'Recovery',
    ),
  ],
};

class MuscleVolume {
  const MuscleVolume(this.muscle, this.direct, this.fractional);

  final String muscle;
  final double direct;
  final double fractional;
}

/// Weekly fractional set breakdown (direct = 1.0, synergist = 0.5).
/// Target hypertrophy/recomp zone: 10–15 fractional sets/week.
List<MuscleVolume> volumeForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    MuscleVolume('Chest', 10, 10.0),
    MuscleVolume('Back', 14, 14.0),
    MuscleVolume('Quads', 14, 14.0),
    MuscleVolume('Hamstrings', 9, 10.5),
    MuscleVolume('Glutes', 10, 13.0),
    MuscleVolume('Side Delts', 7, 10.0),
    MuscleVolume('Rear Delts', 3, 10.0),
    MuscleVolume('Biceps', 4, 11.0),
    MuscleVolume('Triceps', 4, 10.5),
    MuscleVolume('Calves', 8, 8.0),
    MuscleVolume('Core', 6, 9.5),
  ],
  SplitKind.hybridUlppl5 => const [
    MuscleVolume('Chest', 13, 13.0),
    MuscleVolume('Back', 15, 17.0),
    MuscleVolume('Quads', 14, 14.0),
    MuscleVolume('Hamstrings', 9, 10.5),
    MuscleVolume('Glutes', 10, 13.0),
    MuscleVolume('Side Delts', 7, 10.5),
    MuscleVolume('Rear Delts', 4, 11.5),
    MuscleVolume('Biceps', 8, 15.5),
    MuscleVolume('Triceps', 6, 12.5),
    MuscleVolume('Calves', 6, 6.0),
    MuscleVolume('Core', 6, 9.5),
  ],
  SplitKind.fullBody3 => const [
    MuscleVolume('Chest', 6, 7.5),
    MuscleVolume('Back', 9, 9.0),
    MuscleVolume('Quads', 9, 10.5),
    MuscleVolume('Hamstrings', 6, 7.5),
    MuscleVolume('Glutes', 9, 10.5),
    MuscleVolume('Side Delts', 3, 6.0),
    MuscleVolume('Rear Delts', 3, 7.5),
    MuscleVolume('Biceps', 3, 7.5),
    MuscleVolume('Triceps', 3, 7.5),
    MuscleVolume('Calves', 3, 3.0),
    MuscleVolume('Core', 3, 6.0),
  ],
  SplitKind.ppl6 => const [
    MuscleVolume('Chest', 16, 16.0),
    MuscleVolume('Back', 16, 16.0),
    MuscleVolume('Quads', 15, 15.0),
    MuscleVolume('Hamstrings', 7, 10.0),
    MuscleVolume('Glutes', 9, 12.5),
    MuscleVolume('Side Delts', 6, 9.5),
    MuscleVolume('Rear Delts', 6, 14.0),
    MuscleVolume('Biceps', 8, 16.0),
    MuscleVolume('Triceps', 5, 13.0),
    MuscleVolume('Calves', 6, 6.0),
    MuscleVolume('Core', 4, 7.5),
  ],
};

class RecompGuardrail {
  const RecompGuardrail({required this.label, required this.value, required this.detail});

  final String label;
  final String value;
  final String detail;
}

const recompGuardrails = <RecompGuardrail>[
  RecompGuardrail(label: 'Caloric Deficit', value: '10–20%', detail: '≤0.5–0.7% BW/wk · avoid ≥500 kcal crash cuts'),
  RecompGuardrail(label: 'Daily Protein', value: '1.8–2.4 g/kg', detail: '3–5 meals · ~0.3–0.5 g/kg each'),
  RecompGuardrail(label: 'Daily Steps', value: '8k–10k+', detail: 'NEAT floor guards against diet slowdown'),
  RecompGuardrail(label: 'Nightly Sleep', value: '7–9 hrs', detail: 'Preserves fat-to-lean weight loss ratio'),
];

class ExecutionRule {
  const ExecutionRule(this.title, this.subtitle, this.body);

  final String title;
  final String subtitle;
  final String body;
}

const executionRules = <ExecutionRule>[
  ExecutionRule(
    'Specific Warm-Up Ramp',
    '5 min light cardio + dynamic prep + 3 ramp sets',
    'Complete 5 min light walking or cycling, 2–3 min joint mobility, then 2–3 submaximal ramp sets on your opening lift (empty bar × 10, 50% × 6, 75% × 3) without accumulating fatigue.',
  ),
  ExecutionRule(
    'Calibrate Effort with RIR',
    '1–2 RIR compounds · 0–1 RIR safe isolations',
    'Keep heavy free-weight compounds at 1–2 reps in reserve to protect technique and recovery. Reserve 0–1 RIR for pin-loaded machines and single-joint isolations.',
  ),
  ExecutionRule(
    'Eccentric Control & Stretch Pause',
    '2–3s lowering · 0.5–1s bottom pause · crisp lift',
    'Lower every load smoothly over 2–3 seconds, pause cleanly for 0.5–1 second in the deep stretched position without bouncing, and drive up with intent (<2s concentric).',
  ),
  ExecutionRule(
    'Double Progression',
    '+2.5 kg upper · +2.5–5 kg lower when top reps hit',
    'Once you complete the top of the target rep range across all working sets with clean technique and prescribed RIR, add the smallest load increment on your next exposure.',
  ),
  ExecutionRule(
    'When to Deload Early',
    'Week 5 scheduled · trigger early on fatigue signs',
    'Trigger a 5–7 day deload early if main lifts stall for 2+ sessions, familiar loads feel harder, soreness lasts past 72 hours, or sleep degrades. Cut sets 50% at 3–4 RIR and eat at maintenance.',
  ),
];

const warmUpChecklist = <String>[
  '5 min light walking or cycling to raise core temperature',
  '2–3 min dynamic mobility for target joints (hips or shoulders)',
  'Opening lift ramp: empty bar × 10 → 50% × 6 → 75% × 3',
];
