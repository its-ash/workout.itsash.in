import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout/core/blueprint.dart';
import 'package:workout/core/intervals.dart';
import 'package:workout/core/matcher.dart';
import 'package:workout/core/plan.dart';
import 'package:workout/core/profile.dart';
import 'package:workout/core/sessions.dart';
import 'package:workout/core/stretches.dart';
import 'package:workout/data/demos.dart';

void main() {
  group('sessions & blueprint', () {
    test('4-Day U/L has 5 weeks x 4 days with exact set volumes and cardio finisher last for both variants', () {
      for (final profile in WorkoutProfile.values) {
        for (var w = 1; w <= 5; w++) {
          final days = sessionsFor(SplitKind.upperLower4, week: w, profile: profile);
          expect(days, hasLength(4), reason: '${profile.name} week $w');
          expect(days.map((s) => s.dayCode).toList(), ['upper-a', 'lower-a', 'upper-b', 'lower-b']);
          final actualSets = days.fold<int>(0, (a, s) => a + s.totalSets);
          expect(actualSets, cycleWeekOf(w, profile: profile).plannedSets, reason: '${profile.name} week $w sets');
        }
      }
      expect(workoutSessions.map((s) => s.id).toSet(), hasLength(workoutSessions.length));
      for (final s in workoutSessions) {
        expect(s.exercises.last.isCardio, isTrue, reason: '${s.id} must end with cardio');
      }
    });

    test('male and female match day-for-day across every split and week (same dayCode, weekday, focus)', () {
      for (final split in SplitKind.values) {
        final weeks = split.hasWeeklyCycle ? [1, 2, 3, 4, 5] : [1];
        for (final w in weeks) {
          final male = sessionsFor(split, week: w, profile: WorkoutProfile.male);
          final female = sessionsFor(split, week: w, profile: WorkoutProfile.female);
          expect(female.length, male.length, reason: '${split.name} w$w length');
          for (var i = 0; i < male.length; i++) {
            expect(female[i].dayCode, male[i].dayCode, reason: '${split.name} w$w #$i dayCode');
            expect(female[i].weekday, male[i].weekday, reason: '${split.name} w$w #$i weekday');
            expect(female[i].weekdayNumber, male[i].weekdayNumber, reason: '${split.name} w$w #$i weekdayNumber');
            expect(female[i].focus, male[i].focus, reason: '${split.name} w$w #$i focus');
          }
        }
        final maleSched = scheduleForSplit(split, profile: WorkoutProfile.male);
        final femaleSched = scheduleForSplit(split, profile: WorkoutProfile.female);
        for (var i = 0; i < 7; i++) {
          expect(femaleSched[i].kind, maleSched[i].kind, reason: '${split.name} schedule day ${i + 1} kind');
          expect(femaleSched[i].dayCode, maleSched[i].dayCode, reason: '${split.name} schedule day ${i + 1} dayCode');
        }
      }
    });

    test('alternative splits match day counts, schedules, volumes and rules for both variants', () {
      for (final profile in WorkoutProfile.values) {
        expect(sessionsFor(SplitKind.targeted4, profile: profile), hasLength(4));
        expect(sessionsFor(SplitKind.fullBody3, profile: profile), hasLength(3));
        expect(sessionsFor(SplitKind.hybridUlppl5, profile: profile), hasLength(5));
        expect(sessionsFor(SplitKind.ppl6, profile: profile), hasLength(6));
        expect(recompGuardrailsFor(profile), hasLength(4));
        expect(executionRulesFor(profile), hasLength(5));
        for (final s in SplitKind.values) {
          expect(scheduleForSplit(s, profile: profile), hasLength(7));
          expect(volumeForSplit(s, profile: profile), isNotEmpty);
        }
      }
    });

    test('male chest-contour blueprint includes key study exercises', () {
      final maleSessions = sessionsFor(SplitKind.targeted4, profile: WorkoutProfile.male);
      final names = {
        for (final s in maleSessions)
          for (final e in s.exercises) e.name,
      };
      expect(
        names,
        containsAll([
          '30° Incline Dumbbell Press',
          'Bent-Forward Cable Crossover',
          'Pec Deck Machine Fly',
          'Flat Barbell Bench Press',
          '15° Low-Incline Dumbbell Bench Press',
          'Weighted Chest Dip',
          'Horizontal Cable Fly',
          'Feet-Elevated Push-Up',
          'Weighted Front Plank',
          'Cable Torso Rotation',
          'Incline Run HIIT',
        ]),
      );
    });

    test('female variant includes glute triad, bone loading, posture and core exercises', () {
      final femaleSessions = [
        ...sessionsFor(SplitKind.upperLower4, week: 1, profile: WorkoutProfile.female),
        ...sessionsFor(SplitKind.targeted4, profile: WorkoutProfile.female),
      ];
      final names = {
        for (final s in femaleSessions)
          for (final e in s.exercises) e.name,
      };
      expect(
        names,
        containsAll([
          'Barbell Hip Thrust',
          'High-Bar Barbell Back Squat',
          'Barbell Romanian Deadlift',
          'Barbell Sumo Deadlift',
          'Dumbbell Step-Up',
          'Dumbbell Bulgarian Split Squat',
          'Seated Hip Abduction Machine',
          'Side Bridge Hip Abduction',
          'Cable Standing Hip Extension',
          'Cable Pull-Through',
          'High-Pulley Cable Rope Face Pull',
          'Dead Bug',
        ]),
      );
    });

    test('sessionById falls back to the first session for profile', () {
      expect(sessionById('ul-w2-lower-a').dayLabel, 'Lower A');
      expect(sessionById('nope').id, 'ul-w1-upper-a');
      expect(sessionById('nope', profile: WorkoutProfile.female).id, 'f-ul-w1-upper-a');
    });
  });

  group('plan & superset grouping', () {
    test('groups Week 3 antagonist superset pairs cleanly', () {
      final w3UpperA = sessionById('ul-w3-upper-a');
      final blocks = groupExerciseBlocks(w3UpperA.exercises);
      // 4 superset pairs + 1 cardio finisher at the end.
      expect(blocks, hasLength(5));
      expect(blocks.take(4).every((b) => b.isSuperset && b.indices.length == 2), isTrue);
      expect(w3UpperA.exercises[blocks.last.indices.single].isCardio, isTrue);

      final w1UpperA = sessionById('ul-w1-upper-a');
      final straight = groupExerciseBlocks(w1UpperA.exercises);
      expect(straight, hasLength(w1UpperA.exercises.length));
      expect(straight.every((b) => !b.isSuperset), isTrue);
    });

    test('estimates session length and formats clocks', () {
      expect(estimateLiftingMinutes(sessionById('ul-w1-upper-a')), inInclusiveRange(50, 80));
      expect(estimateMinutes(sessionById('ul-w1-upper-a')), inInclusiveRange(75, 115));
      expect(clockLabel(65), '01:05');
      expect(clockLabel(3725), '1:02:05');
      expect(shortClock(125), '2:05');
    });
  });

  group('intervals', () {
    test('totals and range labels across separated conditioning protocols', () {
      expect(inclineWalk12330Plan.totalSeconds, 1800);
      expect(inclineRunHiitPlan.totalSeconds, 1200);
      expect(hiitCardioPlan.totalSeconds, 900);
      expect(zone2WalkPlan.totalSeconds, 2100);
      expect(intervalWalkPlan.totalSeconds, 1200);
      expect(runWalkPlan.totalSeconds, 600);
      expect(intervalWalkPlan.rangeLabel(0), '0:00-2:00');
      expect(intervalWalkPlan.rangeLabel(11), '17:00-20:00');
    });

    test('segment position and calories', () {
      const p = intervalWalkPlan;
      expect(p.indexAt(0), 0);
      expect(p.indexAt(119), 0);
      expect(p.indexAt(120), 1);
      expect(p.indexAt(5000), p.segments.length - 1);
      expect(p.leftInSegment(115), 5);
      expect(p.segmentProgress(60), closeTo(0.5, 1e-9));
      expect(intervalWalkPlan.calories(120), 7);
      expect(inclineWalk12330Plan.calories(1800), inInclusiveRange(260, 340));
    });
  });

  group('matcher', () {
    final db = [
      const ExerciseRecord(
        name: 'barbell bench press',
        bodyPart: 'chest',
        target: 'pectorals',
        equipment: 'barbell',
        secondaryMuscles: [],
      ),
      const ExerciseRecord(
        name: 'dumbbell bench press',
        bodyPart: 'chest',
        target: 'pectorals',
        equipment: 'dumbbell',
        secondaryMuscles: [],
      ),
      const ExerciseRecord(
        name: 'cable seated row',
        bodyPart: 'back',
        target: 'upper back',
        equipment: 'cable',
        secondaryMuscles: ['biceps'],
      ),
      const ExerciseRecord(
        name: 'cable rear delt row (with rope)',
        bodyPart: 'shoulders',
        target: 'delts',
        equipment: 'cable',
        secondaryMuscles: [],
      ),
    ];

    test('exact and canonical override matches', () {
      expect(findExercise('Flat Barbell Bench Press', FocusArea.upper, db), 0);
      expect(findExercise('Flat Dumbbell Bench Press', FocusArea.upper, db), 1);
      expect(findExercise('Seated Cable Row (Neutral Handle)', FocusArea.upper, db), 2);
      expect(findExercise('High-Pulley Cable Rope Face Pull', FocusArea.upper, db), 3);
    });

    test('normalize and singularize', () {
      expect(normalizeName('  30° Incline   Bench! '), '30 incline bench');
      expect(singularize('pulls'), 'pull');
      expect(singularize('press'), 'press');
      expect(singularize('abs'), 'abs');
    });
  });

  group('bundled demos', () {
    final lib = DemoLibrary.parse(File('assets/data/demos.json').readAsStringSync());

    test('every lifting exercise in every split and week has a bundled demo GIF', () {
      for (final s in workoutSessions) {
        for (final ex in s.exercises) {
          if (ex.isCardio) continue;
          final demo = lib.find(s.focus, ex.name);
          expect(demo, isNotNull, reason: '${s.id}: ${ex.name}');
          expect(File(demo!.gif).existsSync(), isTrue, reason: demo.gif);
          expect(demo.steps['en'], isNotEmpty);
        }
      }
    });

    test('stretch GIFs are bundled', () {
      for (final s in stretchingRoutine) {
        expect(File('assets/gifs/${s.gif}').existsSync(), isTrue, reason: s.gif);
      }
    });

    test('no unused GIFs in the APK', () {
      final used = {...lib.demos.values.map((d) => d.gif.split('/').last), ...stretchingRoutine.map((s) => s.gif)};
      final files = Directory('assets/gifs').listSync().map((f) => f.uri.pathSegments.last).toSet();
      expect(files, used);
    });

    test('attribution is kept', () {
      final j = jsonDecode(File('assets/data/demos.json').readAsStringSync()) as Map<String, dynamic>;
      expect(j['attribution'], isNotEmpty);
    });
  });
}
