import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../data/demos.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.demos});

  final DemoLibrary demos;

  @override
  Widget build(BuildContext context) {
    return UiScaffold(
      appBar: const UiAppBar(title: 'Settings'),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const UiListGroup(
            header: 'Program',
            footer:
                'Volume, exercise selection, RIR targets, rest intervals, and separated conditioning follow '
                'evidence-based body recomposition guidelines (10–15 fractional sets per muscle group weekly).',
            children: [
              UiListTile(
                'Evidence-based recomposition blueprint',
                subtitle:
                    'Default 4-Day Upper / Lower with a 4-week progressive rotation plus Week 5 recovery deload. '
                    'Also includes 3-Day Full-Body, 5-Day Hybrid ULPPL, and 6-Day PPL.',
                icon: Icons.fitness_center_rounded,
                maxSubtitleLines: 6,
              ),
              UiListTile(
                'Wall-clock timers & set rest',
                subtitle:
                    'The session clock, between-set rest countdown, and separated conditioning timers stay synced '
                    'even if you switch apps. The screen stays awake while training.',
                icon: Icons.timer_outlined,
                maxSubtitleLines: 6,
              ),
            ],
          ),
          const UiGap(UiSpace.lg),
          UiListGroup(
            header: 'Privacy',
            children: [
              const UiListTile(
                'Everything stays on this phone',
                subtitle:
                    'No account, no ads, no tracking. Workout uses the internet only to check for app '
                    'updates. "Export to Calendar" hands the session to your calendar app and saves the summary image to '
                    'Pictures/Workout.',
                icon: Icons.lock_rounded,
                iconStatus: UiStatus.success,
                maxSubtitleLines: 6,
              ),
              if (demos.attribution.isNotEmpty)
                UiListTile(
                  'Exercise demos',
                  subtitle: demos.attribution,
                  icon: Icons.movie_outlined,
                  iconStatus: UiStatus.neutral,
                ),
            ],
          ),
          const UiGap(UiSpace.lg),
          const UiAppearanceSection(),
          const UiGap(UiSpace.lg),
          const UiUpdateSection(storeId: 'workout', repo: 'workout.itsash.in'),
          const UiGap(UiSpace.lg),
          const UiDeveloperSection(),
        ],
      ),
    );
  }
}
