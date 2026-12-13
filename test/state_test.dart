import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout/core/intervals.dart';
import 'package:workout/core/profile.dart';
import 'package:workout/core/sessions.dart';
import 'package:workout/state/interval_timer.dart';
import 'package:workout/state/rest_timer.dart';
import 'package:workout/state/workout_store.dart';

void main() {
  late DateTime now;
  DateTime clock() => now;

  setUp(() {
    now = DateTime(2026, 12, 2, 18);
    SharedPreferences.setMockInitialValues({});
  });

  group('WorkoutStore', () {
    test('defaults to Male 4-Day Upper/Lower Week 1 Upper A', () async {
      final s = WorkoutStore.forTest(await SharedPreferences.getInstance(), now: clock);
      expect(s.profile, WorkoutProfile.male);
      expect(s.split, SplitKind.upperLower4);
      expect(s.week, 1);
      expect(s.session.id, 'ul-w1-upper-a');
      expect(s.isActive, isFalse);
      s.dispose();
    });

    test('switching profile keeps same day slot, persists, and locks while active', () async {
      final prefs = await SharedPreferences.getInstance();
      final s = WorkoutStore.forTest(prefs, now: clock);
      s.selectSplit(SplitKind.ppl6);
      s.selectDayCode('push-b');
      expect(s.session.id, 'ppl-push-b');

      s.selectProfile(WorkoutProfile.female);
      expect(s.profile, WorkoutProfile.female);
      expect(s.session.id, 'f-ppl-push-b');
      expect(s.session.focus, FocusArea.push);

      s.selectSplit(SplitKind.targeted4);
      expect(s.session.id, 'f-sculpt-d1');

      final restored = WorkoutStore.forTest(prefs, now: clock);
      expect(restored.profile, WorkoutProfile.female);
      expect(restored.split, SplitKind.targeted4);
      expect(restored.session.id, 'f-sculpt-d1');

      restored.start();
      restored.selectProfile(WorkoutProfile.male);
      expect(restored.profile, WorkoutProfile.female, reason: 'profile is locked while a session runs');
      restored.stop();
      s.dispose();
      restored.dispose();
    });

    test('switching week preserves day slot and persists', () async {
      final prefs = await SharedPreferences.getInstance();
      final s = WorkoutStore.forTest(prefs, now: clock);
      s.selectDayCode('lower-a');
      expect(s.session.id, 'ul-w1-lower-a');

      s.selectWeek(3);
      expect(s.week, 3);
      expect(s.session.id, 'ul-w3-lower-a');

      s.selectSplit(SplitKind.hybridUlppl5);
      expect(s.split, SplitKind.hybridUlppl5);
      expect(s.session.id, 'ulppl-upper');

      final again = WorkoutStore.forTest(prefs, now: clock);
      expect(again.split, SplitKind.hybridUlppl5);
      expect(again.session.id, 'ulppl-upper');
      s.dispose();
      again.dispose();
    });

    test('nextSession wraps around inside current week', () async {
      final s = WorkoutStore.forTest(await SharedPreferences.getInstance(), now: clock);
      for (var i = 0; i < 4; i++) {
        s.nextSession();
      }
      expect(s.session.id, 'ul-w1-upper-a');
      s.dispose();
    });

    test('session clock and set progress survive restart and lock plan', () async {
      final prefs = await SharedPreferences.getInstance();
      final s = WorkoutStore.forTest(prefs, now: clock);
      s.start();
      expect(s.toggleSet(0, 1), isTrue);
      expect(s.toggleSet(0, 2), isTrue);
      expect(s.setsDoneFor(0), 2);
      now = now.add(const Duration(minutes: 42, seconds: 7));
      expect(s.elapsed, 42 * 60 + 7);
      s.selectWeek(2);
      expect(s.week, 1, reason: 'plan is locked while a session runs');
      s.dispose();

      final restored = WorkoutStore.forTest(prefs, now: clock);
      expect(restored.isActive, isTrue);
      expect(restored.elapsed, 42 * 60 + 7);
      expect(restored.setsDoneFor(0), 2);
      final result = restored.stop()!;
      expect(result.end.difference(result.begin).inSeconds, 42 * 60 + 7);
      expect(result.completedSets, 2);
      expect(restored.isActive, isFalse);
      expect(restored.isSessionCompleted('ul-w1-upper-a'), isTrue);
      restored.dispose();
    });

    test('completeCurrent marks sets done, advances, and reaches allDone', () async {
      final prefs = await SharedPreferences.getInstance();
      final s = WorkoutStore.forTest(prefs, now: clock);
      s.start();
      final n = s.session.exercises.length;
      s.completeCurrent();
      expect(s.current, 1);
      expect(s.setsDoneFor(0), s.session.exercises.first.sets);
      s.previous();
      expect(s.current, 0);
      for (var i = 0; i < n + 2; i++) {
        s.completeCurrent();
      }
      expect(s.current, n);
      expect(s.allDone, isTrue);
      s.dispose();
    });
  });

  group('RestTimer', () {
    test('counts down, adjusts, beeps on final seconds, and completes', () {
      var beeps = 0;
      final r = RestTimer(now: clock, onBeep: () => beeps++);
      r.start(10, label: 'Bench');
      expect(r.active, isTrue);
      expect(r.remaining, 10);

      r.adjust(5);
      expect(r.remaining, 15);

      for (var i = 0; i < 15; i++) {
        now = now.add(const Duration(seconds: 1));
        r.sync();
      }
      expect(r.completed, isTrue);
      expect(r.active, isFalse);
      expect(beeps, 4); // 3, 2, 1, 0
      r.skip();
      expect(r.visible, isFalse);
      r.dispose();
    });
  });

  group('IntervalTimer', () {
    test('counts from anchor, pauses, resumes, and restores after kill', () async {
      final prefs = await SharedPreferences.getInstance();
      final t = IntervalTimer(inclineWalk12330Plan, prefs, now: clock);
      t.start();
      now = now.add(const Duration(seconds: 130));
      t.sync();
      expect(t.elapsed, 130);
      expect(t.index, 1);
      t.pause();
      now = now.add(const Duration(minutes: 5));
      t.sync();
      expect(t.elapsed, 130);
      t.start();
      now = now.add(const Duration(seconds: 10));
      t.sync();
      expect(t.elapsed, 140);
      t.dispose();

      final restored = IntervalTimer(inclineWalk12330Plan, prefs, now: clock);
      expect(restored.running, isTrue);
      expect(restored.elapsed, 140);
      restored.dispose();
    });

    test('beeps once per second in the last 5 s of a segment', () async {
      var beeps = 0;
      final t = IntervalTimer(
        intervalWalkPlan,
        await SharedPreferences.getInstance(),
        now: clock,
        onBeep: () => beeps++,
      );
      t.start();
      for (var i = 0; i < 125; i++) {
        now = now.add(const Duration(seconds: 1));
        t.sync();
      }
      expect(beeps, 5);
      t.dispose();
    });
  });
}
