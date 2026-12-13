import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme/theme.dart';

import 'app_state.dart';
import 'core/intervals.dart';
import 'core/profile.dart';
import 'data/demos.dart';
import 'platform/platform_channel.dart';
import 'screens/home_screen.dart';
import 'state/interval_timer.dart';
import 'state/rest_timer.dart';
import 'state/workout_store.dart';
import 'theme/bento_palette.dart';

/// Default male brand accent: electric volt chartreuse on obsidian charcoal.
const workoutAccent = maleWorkoutAccent;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool('volt_dark_v4') ?? false)) {
    await prefs.remove(UiAppearance.key);
    await prefs.setBool('volt_dark_v4', true);
  }
  const platform = MethodChannelPlatform();
  final state = AppState(
    store: await WorkoutStore.load(),
    demos: await DemoLibrary.load(),
    restTimer: RestTimer(onBeep: platform.beep),
    cardioTimers: {for (final plan in allCardioPlans) plan.id: IntervalTimer(plan, prefs, onBeep: platform.beep)},
    platform: platform,
  );
  runApp(WorkoutApp(state: state));
}

class WorkoutApp extends StatefulWidget {
  const WorkoutApp({super.key, required this.state});

  final AppState state;

  @override
  State<WorkoutApp> createState() => _WorkoutAppState();
}

class _WorkoutAppState extends State<WorkoutApp> {
  late WorkoutProfile _profile;
  late final UiThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _profile = widget.state.store.profile;
    _themeController = UiThemeController(mode: ThemeMode.dark, accent: workoutAccentFor(_profile));
    widget.state.store.addListener(_syncProfile);
  }

  @override
  void didUpdateWidget(WorkoutApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.store != widget.state.store) {
      oldWidget.state.store.removeListener(_syncProfile);
      widget.state.store.addListener(_syncProfile);
      _syncProfile();
    }
  }

  void _syncProfile() {
    final next = widget.state.store.profile;
    if (next == _profile) return;
    _themeController.accent = workoutAccentFor(next);
    setState(() => _profile = next);
  }

  @override
  void dispose() {
    widget.state.store.removeListener(_syncProfile);
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UiApp(
      title: 'Workout',
      controller: _themeController,
      builder: (context, child) => WorkoutProfileScope(profile: _profile, child: child ?? const SizedBox.shrink()),
      home: HomeScreen(state: widget.state),
    );
  }
}
