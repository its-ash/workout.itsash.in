import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme/theme.dart';
import 'package:workout/app_state.dart';
import 'package:workout/core/intervals.dart';
import 'package:workout/core/profile.dart';
import 'package:workout/data/demos.dart';
import 'package:workout/main.dart';
import 'package:workout/platform/platform_channel.dart';
import 'package:workout/screens/interval_timer_dialog.dart';
import 'package:workout/state/interval_timer.dart';
import 'package:workout/state/rest_timer.dart';
import 'package:workout/state/workout_store.dart';
import 'package:workout/theme/bento_palette.dart';
import 'package:workout/widgets/bento_widgets.dart';

class FakePlatform implements WorkoutPlatform {
  final calls = <String>[];
  String? calendarTitle;
  String? calendarDetails;
  Uint8List? savedPng;

  @override
  Future<void> beep() async => calls.add('beep');

  @override
  Future<void> keepScreenOn(bool on) async => calls.add('screen:$on');

  @override
  Future<void> addToCalendar({
    required String title,
    required String details,
    required String location,
    required DateTime begin,
    required DateTime end,
  }) async {
    calls.add('calendar');
    calendarTitle = title;
    calendarDetails = details;
  }

  @override
  Future<String?> saveImage(Uint8List png, String fileName) async {
    calls.add('save:$fileName');
    savedPng = png;
    return 'Pictures/Workout/$fileName';
  }

  @override
  Future<void> shareImage(Uint8List png, String fileName) async => calls.add('share');

  @override
  Future<void> showTimerNotification({
    required int id,
    required String title,
    required String text,
    int? baseMs,
    bool countDown = false,
  }) async => calls.add('notify:$id:$text');

  @override
  Future<void> cancelNotification(int id) async => calls.add('cancel:$id');
}

void main() {
  UiTypography.useGoogleFonts = false;
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(AppState, FakePlatform)> pumpApp(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final platform = FakePlatform();
    final state = AppState(
      store: WorkoutStore.forTest(prefs),
      demos: DemoLibrary.parse(File('assets/data/demos.json').readAsStringSync()),
      restTimer: RestTimer(onBeep: platform.beep),
      cardioTimers: {for (final p in allCardioPlans) p.id: IntervalTimer(p, prefs)},
      platform: platform,
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(WorkoutApp(state: state));
    await tester.pump(const Duration(milliseconds: 500));
    return (state, platform);
  }

  testWidgets('simple dashboard shows session, auto cardio last, and switches weeks/days', (tester) async {
    final (state, _) = await pumpApp(tester);
    expect(find.text('Upper-Chest & Back Priority'), findsWidgets);
    expect(find.text('30° Incline Barbell Bench Press'), findsOneWidget);
    expect(find.text('Bent-Forward Cable Crossover'), findsOneWidget);
    expect(find.text('12-3-30 Incline Walk'), findsOneWidget);
    expect(find.text('Your Progress'), findsNothing);
    expect(find.text('Session\nVolume'), findsNothing);

    await tester.drag(find.byType(ListView).first, const Offset(-180, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lower A'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.store.session.id, 'ul-w1-lower-a');
    expect(find.text('High-Bar Barbell Back Squat'), findsOneWidget);
    expect(find.text('Incline Run HIIT'), findsOneWidget);

    await tester.ensureVisible(find.text('W3 · Supersets'));
    await tester.tap(find.text('W3 · Supersets'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.store.session.id, 'ul-w3-lower-a');
    expect(find.textContaining('Superset A1'), findsOneWidget);
  });

  testWidgets('back button shows exit confirmation popup', (tester) async {
    await pumpApp(tester);
    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exit Workout?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Exit Workout?'), findsNothing);
  });

  testWidgets('start, log set with rest timer, stop and export image + calendar', (tester) async {
    final (state, platform) = await pumpApp(tester);
    await tester.tap(find.text('Start Workout'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.store.isActive, isTrue);
    expect(platform.calls, contains('screen:true'));
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('EXERCISE 1 OF 9'), findsOneWidget);

    // Log set 1 -> auto-starts rest timer.
    await tester.ensureVisible(find.text('Set 1'));
    await tester.tap(find.text('Set 1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.store.setsDoneFor(0), 1);
    expect(state.restTimer.active, isTrue);
    expect(find.text('REST TIMER'), findsOneWidget);

    // Complete exercise -> moves on, notification updates.
    await tester.ensureVisible(find.text('Complete exercise'));
    await tester.tap(find.text('Complete exercise'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.store.current, 1);
    expect(find.text('EXERCISE 2 OF 9'), findsOneWidget);
    expect(platform.calls.last, startsWith('notify:1:2/'));

    await tester.tap(find.text('Stop'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Stop & export to Calendar'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.store.isActive, isFalse);
    expect(find.text('Workout complete'), findsOneWidget);

    for (var i = 0; i < 20 && !platform.calls.contains('calendar'); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(platform.calls.where((c) => c.startsWith('save:workout_')), hasLength(1));
    expect(platform.savedPng, isNotNull);
    expect(platform.savedPng!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(platform.calendarTitle, contains('W1 Upper A'));
    expect(platform.calendarDetails, contains('30° Incline Barbell Bench Press'));

    await tester.tap(find.text('Share image'));
    for (var i = 0; i < 10 && platform.calls.last != 'share'; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(platform.calls.last, 'share');
  });

  testWidgets('cardio tab opens 12-3-30 timer and closing keeps it running with banner', (tester) async {
    final (state, platform) = await pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(VoltBottomNav), matching: find.text('Cardio')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('12-3-30 Incline Walk'), findsOneWidget);

    await tester.tap(find.text('Start Timer').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(IntervalTimerDialog), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(IntervalTimerDialog), matching: find.text('Start')));
    await tester.pump(const Duration(milliseconds: 300));
    final walkTimer = state.timerFor(inclineWalk12330Plan.id);
    expect(walkTimer.running, isTrue);
    expect(platform.calls.any((c) => c.startsWith('notify:2:')), isTrue);

    await tester.tap(find.byTooltip('Close (the timer keeps running)'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(walkTimer.running, isTrue);
    expect(find.byType(UiPromoBanner), findsOneWidget);
    walkTimer.reset();
    await tester.pump(const Duration(milliseconds: 300));
    expect(platform.calls, contains('cancel:2'));
  });

  testWidgets('plan tab shows schedule, guardrails and switches week', (tester) async {
    final (state, _) = await pumpApp(tester);
    await tester.tap(find.text('Plan'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('7-day master schedule'), findsOneWidget);
    expect(find.text('Recomposition guardrails'), findsOneWidget);

    await tester.tap(find.text('Cycle'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('W2 · Heavy'));
    await tester.tap(find.text('W2 · Heavy'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(state.store.week, 2);
  });

  testWidgets('settings switches between Male Volt and Female Rose Pink variants', (tester) async {
    final (state, _) = await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Training Variant'), findsOneWidget);
    expect(find.byType(UiAppearanceSection), findsOneWidget);
    expect(find.byType(UiUpdateSection), findsOneWidget);
    expect(find.byType(UiDeveloperSection), findsOneWidget);

    // Switch to Female variant -> Rose Pink accent + glute/posture routines.
    await tester.tap(find.text('Female'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.store.profile, WorkoutProfile.female);
    final femaleCtx = tester.element(find.text('Training Variant'));
    expect(BentoPalette.of(femaleCtx).volt.fill, femaleWorkoutAccent);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Posture, Back & Shoulders'), findsWidgets);
    expect(find.text('Wide-Pronated Lat Pulldown'), findsOneWidget);
    expect(find.text('High-Pulley Cable Rope Face Pull'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(-180, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Lower A'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Glute Thrust & Axial Load'), findsWidgets);
    expect(find.text('Barbell Hip Thrust'), findsOneWidget);
    expect(find.text('Dumbbell Step-Up'), findsOneWidget);
    expect(find.text('Seated Hip Abduction Machine'), findsOneWidget);
  });
}
