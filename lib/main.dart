import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme/theme.dart';

import 'app_state.dart';
import 'core/intervals.dart';
import 'data/demos.dart';
import 'platform/platform_channel.dart';
import 'screens/home_screen.dart';
import 'state/interval_timer.dart';
import 'state/rest_timer.dart';
import 'state/workout_store.dart';

/// Brand accent: electric volt chartreuse on obsidian charcoal.
const workoutAccent = Color(0xFFCCF82A);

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

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return UiApp(
      title: 'Workout',
      accent: workoutAccent,
      themeMode: ThemeMode.dark,
      home: HomeScreen(state: state),
    );
  }
}
