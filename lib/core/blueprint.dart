/// Science-backed blueprint metadata for Male (upper-chest contour & fat loss)
/// and Female (glute triad, bone density & posture) training variants:
/// 4-week progressive cycle + deload, 7-day master schedules, weekly fractional
/// volume targets, execution rules, and recomposition guardrails.
library;

import 'profile.dart';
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
    repScheme: 'Compounds 6–10 (2 RIR) · Acc 10–15 (1–2 RIR)',
    restScheme: 'Compounds 2 min · Acc 90s',
    objective: 'Groove 15°–30° upper-chest mechanics, compound fat-loss lifts, and baseline weights.',
    plannedSets: 90,
    tempo: '3-1-1-0',
  ),
  CycleWeek(
    number: 2,
    code: 'W2',
    shortName: 'Heavy',
    title: 'Heavy Mechanical Tension',
    repScheme: 'Primaries 5–8 (1–2 RIR) · Acc 8–12 (1 RIR)',
    restScheme: 'Primaries 2.5–3 min · Acc 90–120s',
    objective: 'Recruit high-threshold motor units at ≥80% 1RM to preserve lean muscle during a cut.',
    plannedSets: 91,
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
    plannedSets: 88,
  ),
  CycleWeek(
    number: 5,
    code: 'W5',
    shortName: 'Deload',
    title: 'Structured Recovery Deload',
    repScheme: 'Week 1 lifts · ~50% sets · 3–4 RIR',
    restScheme: '90–120s · 90–100% normal weight',
    objective: 'Clear joint and CNS fatigue at maintenance calories before starting Cycle 2 heavier.',
    plannedSets: 54,
    isDeload: true,
  ),
];

const femaleCycleWeeks = <CycleWeek>[
  CycleWeek(
    number: 1,
    code: 'W1',
    shortName: 'Foundation',
    title: 'Glute Triad & Posture Foundation',
    repScheme: 'Compounds 6–12 (2 RIR) · Acc 12–15 (1 RIR)',
    restScheme: 'Compounds 90–120s · Acc 60–75s',
    objective: 'Master peak hip-thrust lockout, deep-stretch hinges, axial bone loading, and posture pulls.',
    plannedSets: 80,
    tempo: '3-1-1-0',
  ),
  CycleWeek(
    number: 2,
    code: 'W2',
    shortName: 'Heavy',
    title: 'Heavy Strength & Bone Density',
    repScheme: 'Primaries 5–8 (2 RIR) · Acc 10–15 (1 RIR)',
    restScheme: 'Primaries 2 min · Acc 60–90s',
    objective: 'Progressive axial loading (squats, RDLs, standing OHP) stimulates bone mineral density.',
    plannedSets: 81,
  ),
  CycleWeek(
    number: 3,
    code: 'W3',
    shortName: 'Supersets',
    title: 'Metabolic Antagonist Supersets',
    repScheme: 'Paired lifts 10–15 (1 RIR) · Glute Med/Core 12–20',
    restScheme: '45–60s after Move 1 · 60–90s after Move 2',
    objective: 'Leverage higher female Type I fatigue resistance for dense, sculpted training blocks.',
    plannedSets: 83,
  ),
  CycleWeek(
    number: 4,
    code: 'W4',
    shortName: 'Peak',
    title: 'Peak Glute & Posture Intensification',
    repScheme: 'Compounds 8–12 (1 RIR) · Iso 12–20 (0 RIR + Finisher)',
    restScheme: 'Compounds 90–120s · Iso 60s',
    objective: 'Peak overload via final-set drop sets and rest-pause on abductors, curls, and rear delts.',
    plannedSets: 79,
  ),
  CycleWeek(
    number: 5,
    code: 'W5',
    shortName: 'Deload',
    title: 'Structured Recovery Deload',
    repScheme: 'Week 1 lifts · ~50% sets · 3–4 RIR',
    restScheme: '90s · 90–100% normal weight',
    objective: 'Restore connective tissue and energy balance at maintenance before starting Cycle 2 heavier.',
    plannedSets: 51,
    isDeload: true,
  ),
];

List<CycleWeek> cycleWeeksFor(WorkoutProfile profile) => profile.isFemale ? femaleCycleWeeks : cycleWeeks;

CycleWeek cycleWeekOf(int week, {WorkoutProfile profile = WorkoutProfile.male}) {
  final list = cycleWeeksFor(profile);
  return list.firstWhere((w) => w.number == week, orElse: () => list.first);
}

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

List<WeeklyScheduleDay> scheduleForSplit(SplitKind split, {WorkoutProfile profile = WorkoutProfile.male}) =>
    profile.isFemale ? _femaleScheduleForSplit(split) : _maleScheduleForSplit(split);

List<WeeklyScheduleDay> _maleScheduleForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Upper A',
      subtitle: '30° incline, crossovers + vertical pull',
      duration: '55–65 min',
      dayCode: 'upper-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Lower A + Run HIIT',
      subtitle: 'Heavy squat, RDL, lunges, planks & incline run HIIT',
      duration: '55–65 min',
      dayCode: 'lower-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk (MICT)',
      subtitle: '12% grade, 3.0 mph · ~308 kcal · steady fat loss',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Upper B',
      subtitle: '15° incline DB, pec deck, dips & mid-back rows',
      duration: '55–65 min',
      dayCode: 'upper-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Lower B',
      subtitle: 'Hip thrust, leg press, split squat & torso rotations',
      duration: '55–65 min',
      dayCode: 'lower-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.cardio,
      title: 'Incline Run HIIT',
      subtitle: '8 × 45s incline run / 60s walk · high fat-loss output',
      duration: '20 min',
      cardioPlanId: 'incline_run_hiit',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '8k–10k casual steps, limit alcohol, 7–9h sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.targeted4 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Day 1 · Upper Chest & Back',
      subtitle: '30° incline, crossovers, pec deck, cable row & pulldown',
      duration: '50–60 min',
      dayCode: 'day-1',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Day 2 · Lower + Run HIIT',
      subtitle: 'Squats, RDLs, walking lunges + 20 min incline run HIIT',
      duration: '55–65 min',
      dayCode: 'day-2',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk',
      subtitle: 'Brisk incline walk supporting 500 kcal daily deficit',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Day 3 · Full Chest & Pull',
      subtitle: 'Flat press, 15° incline, dips/cable fly & single-arm row',
      duration: '50–60 min',
      dayCode: 'day-3',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.rest,
      title: 'Active Recovery Walk',
      subtitle: '8k–10k casual steps, mobility, high protein intake',
      duration: 'Recovery',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Day 4 · Core & Cardio',
      subtitle: 'Planks, torso rotations, deep push-ups + Zone 2 walk',
      duration: '55–65 min',
      dayCode: 'day-4',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: '7–9h sleep protects cortisol and T:E2 balance',
      duration: 'Recovery',
    ),
  ],
  SplitKind.fullBody3 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Full-Body A',
      subtitle: 'Squat, 30° incline press, pulldown, calves',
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
      title: 'Incline Run HIIT',
      subtitle: 'Weight-bearing running intervals for fat-mass reduction',
      duration: '20 min',
      cardioPlanId: 'incline_run_hiit',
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
      subtitle: 'Heavy 30° incline, rows, and long-length arms',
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
      subtitle: 'Dips, overhead press, pec deck fly, delts, triceps',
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
      subtitle: '30° incline, flat press, pec deck, side delts & triceps',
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
      subtitle: 'Overhead press, dips, low-to-high fly, triceps',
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

List<WeeklyScheduleDay> _femaleScheduleForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Upper A',
      subtitle: 'Lat pulldown, overhead press, posture rows & face pulls',
      duration: '45–55 min',
      dayCode: 'upper-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Lower A',
      subtitle: 'Hip thrust, back squat, RDL, step-ups & abductors',
      duration: '50–60 min',
      dayCode: 'lower-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk',
      subtitle: '12% grade, 3.0 mph · ~41% fat oxidation · glute-friendly',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Upper B',
      subtitle: 'Assisted pull-up, cable row, delts, arms & deep core',
      duration: '45–55 min',
      dayCode: 'upper-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Lower B',
      subtitle: 'Sumo deadlift, split squat, pull-through & glute kickback',
      duration: '50–60 min',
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
      title: 'Full Rest & Mobility',
      subtitle: '8k–10k steps, gentle stretching, 7–9h restorative sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.targeted4 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Day 1 · Upper Sculpt',
      subtitle: 'Back width, shoulder framing, face pulls & rows',
      duration: '45–55 min',
      dayCode: 'day-1',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Day 2 · Glute & Quad',
      subtitle: 'Hip thrust, back squat, step-ups, abductors & dead bug',
      duration: '50–60 min',
      dayCode: 'day-2',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: '12-3-30 Incline Walk',
      subtitle: 'Low-impact incline climb supporting recomp',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Day 3 · Pull & Arms',
      subtitle: 'Assisted pull-ups, cable row, rear delts & toned arms',
      duration: '45–55 min',
      dayCode: 'day-3',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.rest,
      title: 'Active Recovery',
      subtitle: '8k–10k casual steps and hip-opener mobility',
      duration: 'Recovery',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Day 4 · Glute & Core',
      subtitle: 'RDL, sumo deadlift, split squat, kickbacks & Pallof',
      duration: '50–60 min',
      dayCode: 'day-4',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Recovery',
      subtitle: 'Restorative sleep, hydration & bone-health nutrition',
      duration: 'Recovery',
    ),
  ],
  SplitKind.fullBody3 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Full-Body A',
      subtitle: 'Hip thrust, back squat, pulldown, abductors & core',
      duration: '50–60 min',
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
      subtitle: 'RDL, split squat, posture row, overhead press & face pulls',
      duration: '50–60 min',
      dayCode: 'fb-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.cardio,
      title: 'Zone 2 Incline Walk',
      subtitle: 'Conversational aerobic base and leg flush',
      duration: '35 min',
      cardioPlanId: 'zone2_walk',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Full-Body C',
      subtitle: 'Sumo deadlift, step-up, assisted pull-up & kickbacks',
      duration: '50–60 min',
      dayCode: 'fb-c',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.cardio,
      title: 'Low-Impact HIIT Intervals',
      subtitle: 'VO2max and calorie expansion without impact',
      duration: '15 min',
      cardioPlanId: 'hiit_erg',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Mobility',
      subtitle: '8k–10k steps, stretching, 7–9h sleep',
      duration: 'Recovery',
    ),
  ],
  SplitKind.hybridUlppl5 => const [
    WeeklyScheduleDay(
      weekdayNumber: 1,
      weekday: 'Mon',
      kind: ScheduleKind.lift,
      title: 'Upper',
      subtitle: 'Back width, overhead press, posture rows & face pulls',
      duration: '45–55 min',
      dayCode: 'upper',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Lower',
      subtitle: 'Hip thrust, back squat, RDL, step-ups & abductors',
      duration: '50–60 min',
      dayCode: 'lower',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.cardio,
      title: 'Rest or 12-3-30 Walk',
      subtitle: 'Optional mid-week incline walk recovery',
      duration: '30 min',
      cardioPlanId: 'incline_12330',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Push',
      subtitle: 'Standing press, incline press, side delts & triceps',
      duration: '45–55 min',
      dayCode: 'push',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Pull',
      subtitle: 'Assisted pull-ups, cable rows, face pulls, rear delts & curls',
      duration: '45–55 min',
      dayCode: 'pull',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Legs',
      subtitle: 'Sumo deadlift, single-leg thrust, split squat & kickbacks',
      duration: '50–60 min',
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
      subtitle: 'Overhead press, 15° incline, side delts & triceps',
      duration: '40–50 min',
      dayCode: 'push-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 2,
      weekday: 'Tue',
      kind: ScheduleKind.lift,
      title: 'Pull A',
      subtitle: 'Pulldowns, posture rows, face pulls & curls',
      duration: '40–50 min',
      dayCode: 'pull-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 3,
      weekday: 'Wed',
      kind: ScheduleKind.lift,
      title: 'Legs A',
      subtitle: 'Hip thrust, back squat, RDL, step-ups & abductors',
      duration: '45–55 min',
      dayCode: 'legs-a',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 4,
      weekday: 'Thu',
      kind: ScheduleKind.lift,
      title: 'Push B',
      subtitle: 'Standing press, flat press, lateral delts & triceps',
      duration: '40–50 min',
      dayCode: 'push-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 5,
      weekday: 'Fri',
      kind: ScheduleKind.lift,
      title: 'Pull B',
      subtitle: 'Assisted pull-ups, rows, rear delts, face pulls & curls',
      duration: '40–50 min',
      dayCode: 'pull-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 6,
      weekday: 'Sat',
      kind: ScheduleKind.lift,
      title: 'Legs B',
      subtitle: 'Sumo deadlift, split squat, pull-through & kickbacks',
      duration: '45–55 min',
      dayCode: 'legs-b',
    ),
    WeeklyScheduleDay(
      weekdayNumber: 7,
      weekday: 'Sun',
      kind: ScheduleKind.rest,
      title: 'Full Rest & Mobility',
      subtitle: '8k–10k steps, stretching, 7–9h sleep',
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
List<MuscleVolume> volumeForSplit(SplitKind split, {WorkoutProfile profile = WorkoutProfile.male}) =>
    profile.isFemale ? _femaleVolumeForSplit(split) : _maleVolumeForSplit(split);

List<MuscleVolume> _maleVolumeForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    MuscleVolume('Upper & Mid Chest', 16, 16.0),
    MuscleVolume('Back', 14, 14.0),
    MuscleVolume('Quads', 14, 14.0),
    MuscleVolume('Hamstrings', 9, 10.5),
    MuscleVolume('Glutes', 10, 13.0),
    MuscleVolume('Side Delts', 6, 9.5),
    MuscleVolume('Rear Delts', 3, 10.0),
    MuscleVolume('Biceps', 4, 11.0),
    MuscleVolume('Triceps', 4, 12.0),
    MuscleVolume('Calves', 8, 8.0),
    MuscleVolume('Core', 6, 9.5),
  ],
  SplitKind.targeted4 => const [
    MuscleVolume('Upper & Mid Chest', 18, 19.5),
    MuscleVolume('Back', 12, 13.5),
    MuscleVolume('Quads', 13, 14.5),
    MuscleVolume('Hamstrings', 6, 9.0),
    MuscleVolume('Glutes', 9, 12.5),
    MuscleVolume('Rear Delts', 3, 9.0),
    MuscleVolume('Core Endurance', 13, 13.0),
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

List<MuscleVolume> _femaleVolumeForSplit(SplitKind split) => switch (split) {
  SplitKind.upperLower4 => const [
    MuscleVolume('Glutes', 16, 19.0),
    MuscleVolume('Glute Medius', 6, 10.5),
    MuscleVolume('Hamstrings', 9, 12.0),
    MuscleVolume('Quads', 9, 12.0),
    MuscleVolume('Upper Back & Lats', 13, 14.5),
    MuscleVolume('Shoulders & Rear Delts', 12, 15.0),
    MuscleVolume('Chest', 6, 7.5),
    MuscleVolume('Arms', 6, 12.0),
    MuscleVolume('Deep Core', 6, 10.5),
  ],
  SplitKind.targeted4 => const [
    MuscleVolume('Glutes', 20, 24.0),
    MuscleVolume('Glute Medius', 9, 13.5),
    MuscleVolume('Hamstrings', 10, 13.0),
    MuscleVolume('Quads', 12, 14.5),
    MuscleVolume('Upper Back & Posture', 10, 11.5),
    MuscleVolume('Shoulders', 10, 12.0),
    MuscleVolume('Deep Core', 6, 10.5),
  ],
  SplitKind.fullBody3 => const [
    MuscleVolume('Glutes', 12, 16.5),
    MuscleVolume('Glute Medius', 6, 9.0),
    MuscleVolume('Quads & Hams', 9, 12.0),
    MuscleVolume('Upper Back & Posture', 12, 13.5),
    MuscleVolume('Shoulders & Press', 9, 10.5),
    MuscleVolume('Deep Core', 6, 9.0),
  ],
  SplitKind.hybridUlppl5 => const [
    MuscleVolume('Glutes', 20, 24.0),
    MuscleVolume('Glute Medius', 7, 11.5),
    MuscleVolume('Hamstrings', 10, 13.0),
    MuscleVolume('Quads', 12, 14.0),
    MuscleVolume('Upper Back & Posture', 15, 16.5),
    MuscleVolume('Shoulders', 11, 13.5),
    MuscleVolume('Arms', 7, 13.5),
    MuscleVolume('Deep Core', 6, 10.0),
  ],
  SplitKind.ppl6 => const [
    MuscleVolume('Glutes', 19, 23.0),
    MuscleVolume('Glute Medius', 6, 10.5),
    MuscleVolume('Hamstrings', 9, 12.0),
    MuscleVolume('Quads', 9, 12.0),
    MuscleVolume('Upper Back & Posture', 16, 17.5),
    MuscleVolume('Shoulders', 13, 15.0),
    MuscleVolume('Arms', 7, 13.0),
    MuscleVolume('Deep Core', 9, 12.0),
  ],
};

class RecompGuardrail {
  const RecompGuardrail({required this.label, required this.value, required this.detail});

  final String label;
  final String value;
  final String detail;
}

const recompGuardrails = <RecompGuardrail>[
  RecompGuardrail(
    label: 'Caloric Deficit',
    value: '~500 kcal',
    detail: '0.5–0.7% BW/wk · 12–24 wk recomposition block',
  ),
  RecompGuardrail(
    label: 'Daily Protein',
    value: '1.6–2.3 g/kg',
    detail: 'Protects hard pectoral muscle while leaning down',
  ),
  RecompGuardrail(
    label: 'Healthy Fats',
    value: '≥25% kcal',
    detail: 'Never crash dietary fat — low-fat cuts drop testosterone',
  ),
  RecompGuardrail(
    label: 'Sleep & Alcohol',
    value: '7–9h · Limit',
    detail: 'Controls cortisol & supports testosterone-to-estrogen ratio',
  ),
];

const femaleRecompGuardrails = <RecompGuardrail>[
  RecompGuardrail(
    label: 'Caloric Deficit',
    value: '10–15%',
    detail: '0.4–0.6% BW/wk · steady cut protects hormones & cycle',
  ),
  RecompGuardrail(
    label: 'Daily Protein',
    value: '1.6–2.2 g/kg',
    detail: '3–4 meals · fuels glute & lean muscle synthesis',
  ),
  RecompGuardrail(
    label: 'Bone Cofactors',
    value: 'Ca + Vit D3',
    detail: 'Calcium, Vitamin D3 & Magnesium support axial BMD gains',
  ),
  RecompGuardrail(
    label: 'Steps & Sleep',
    value: '8k–10k · 7–9h',
    detail: 'Daily NEAT + deep sleep sustain energy and recovery',
  ),
];

List<RecompGuardrail> recompGuardrailsFor(WorkoutProfile profile) =>
    profile.isFemale ? femaleRecompGuardrails : recompGuardrails;

class ExecutionRule {
  const ExecutionRule(this.title, this.subtitle, this.body);

  final String title;
  final String subtitle;
  final String body;
}

const executionRules = <ExecutionRule>[
  ExecutionRule(
    'Upper-Chest Contouring (15°–30°)',
    'Prioritize 15°–30° incline + flat press, skip decline',
    'Ultrasound and EMG trials show 15°–30° incline presses grow upper-chest thickness significantly more than flat bench alone while developing mid/lower fibers equally. Keep elbows ~45° from torso, skip steep 45°–60° or −15° decline sets, and avoid shoulder hyperextension on pec-deck and cable crossovers.',
  ),
  ExecutionRule(
    'Chest Fat vs. Glandular Tissue',
    'Systemic fat loss reshapes fat; red flags need medical review',
    'You cannot spot-reduce chest fat or dissolve fibrotic glandular tissue with exercises alone. Pair a 12–24 week ~500 kcal deficit, compound lifts, and weight-bearing cardio to lower body fat and improve testosterone-to-estrogen balance. Seek prompt medical evaluation for any hard, off-center, unilateral, or rapidly growing lump, skin dimpling, nipple retraction/discharge, or a persistent firm disc behind the nipple.',
  ),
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
    'Double Progression & Deload',
    '+2.5 kg upper · +2.5–5 kg lower · Week 5 recovery',
    'Add the smallest load increment once you complete the top of the rep range cleanly across all working sets. Trigger a Week 5 deload (50% sets, 3–4 RIR, maintenance calories) to clear fatigue.',
  ),
];

const femaleExecutionRules = <ExecutionRule>[
  ExecutionRule(
    'Glute Hypertrophy Triad',
    'Shortened peak + lengthened hinge + unilateral & abduction',
    'EMG and MRI studies show maximal glute growth requires combining shortened peak hip extension (hip thrusts with 1s squeeze), stretched hinges (RDLs, pull-throughs), deep unilateral flexion (step-ups, Bulgarian split squats), and gluteus medius abduction (seated machine, side-bridge hip abduction).',
  ),
  ExecutionRule(
    'Axial Loading for Bone Density (LIFTMOR)',
    'Progressive squats, hinges & overhead presses protect BMD',
    'Wolff’s Law and clinical trials (LIFTMOR) confirm that progressive axial skeletal loading through the spine and hips — back squats, sumo/Romanian deadlifts, and overhead presses — stimulates osteoblast bone remodeling and supports long-term skeletal health.',
  ),
  ExecutionRule(
    '2:1 Pull-to-Push Posture Balance',
    'Upper back & rear delts frame shoulders and open posture',
    'Prioritize lat pulldowns, chest-supported rows, and high-rep rope face pulls to strengthen scapular retractors and rotator cuffs, reversing forward-rounded shoulders while creating waist-framing shoulder symmetry.',
  ),
  ExecutionRule(
    'Faster Recovery & Proximity to Failure',
    '60–120s crisp rests · train close to 1–2 RIR',
    'Higher Type I fiber proportion gives females superior fatigue resistance between sets. Use crisp 60–90s rests on accessories (90–120s on heavy compounds) while pushing working sets genuinely close to 1–2 reps in reserve.',
  ),
  ExecutionRule(
    'Double Progression & Deload',
    '+1–2.5 kg upper · +2.5 kg lower · Week 5 recovery',
    'Increase weight by the smallest available jump once every set hits the top of the target rep range with crisp form. Take Week 5 at ~50% volume and maintenance calories to recharge.',
  ),
];

List<ExecutionRule> executionRulesFor(WorkoutProfile profile) =>
    profile.isFemale ? femaleExecutionRules : executionRules;

const warmUpChecklist = <String>[
  '5 min light walking or cycling to raise core temperature',
  '2–3 min dynamic mobility for target joints (hips or shoulders)',
  'Opening lift ramp: empty bar × 10 → 50% × 6 → 75% × 3',
];
