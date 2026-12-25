import '../platform/health.dart';
import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/profile.dart';
import '../data/demos.dart';
import '../state/workout_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store, required this.demos});

  final WorkoutStore store;
  final DemoLibrary demos;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final profile = store.profile;
        final isFemale = profile.isFemale;

        return UiScaffold(
          appBar: const UiAppBar(title: 'Settings'),
          scrollable: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UiListGroup(
                header: 'Training Variant',
                footer: store.isActive
                    ? 'Finish or stop your active workout session before switching variants.'
                    : 'Switches the exercise library, weekly splits, coaching rules, and app accent palette.',
                children: [
                  UiListTile(
                    'App variant',
                    subtitle: '${profile.themeLabel} · ${profile.tagline}',
                    icon: isFemale ? Icons.female_rounded : Icons.male_rounded,
                    maxSubtitleLines: 3,
                    trailing: SizedBox(
                      width: 196,
                      child: UiSegmentedControl<WorkoutProfile>(
                        const [
                          UiSegment(WorkoutProfile.male, label: 'Male', icon: Icons.male_rounded),
                          UiSegment(WorkoutProfile.female, label: 'Female', icon: Icons.female_rounded),
                        ],
                        value: profile,
                        size: UiSize.sm,
                        onChanged: store.isActive ? null : store.selectProfile,
                      ),
                    ),
                  ),
                ],
              ),
              const UiGap(UiSpace.lg),
              UiListGroup(
                header: 'Program',
                footer: isFemale
                    ? 'Glute hypertrophy triad (shortened thrust, stretched hinge, unilateral & abduction), '
                          'LIFTMOR axial bone loading, and 2:1 pull-to-push posture balance.'
                    : 'Volume, 15°–30° upper-chest contouring biomechanics, compound fat-loss lifts, RIR targets, '
                          'and weight-bearing conditioning follow evidence-based recomposition research.',
                children: [
                  UiListTile(
                    isFemale ? 'Female evidence-based sculpt blueprint' : 'Male chest-contour & recomp blueprint',
                    subtitle: isFemale
                        ? 'Default 4-Day Upper / Lower with a 4-week progressive cycle plus Week 5 deload. '
                              'Also includes 4-Day Glute & Hourglass, 3-Day Full-Body Sculpt, 5-Day Hybrid ULPPL, '
                              'and 6-Day PPL — aligned day-for-day with the Male splits.'
                        : 'Default 4-Day Upper / Lower with a 4-week progressive cycle plus Week 5 deload. '
                              'Also includes 4-Day Chest Contour, 3-Day Full-Body, 5-Day Hybrid ULPPL, and 6-Day PPL.',
                    icon: Icons.fitness_center_rounded,
                    maxSubtitleLines: 6,
                  ),
                  const UiListTile(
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
                    'Optional sharing',
                    subtitle:
                        'Authorized apps can read shared Health Connect records. Workout uses the internet only to check for app '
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
              const HealthSection(),
              const UiGap(UiSpace.lg),
              const UiAppearanceSection(),
              const UiGap(UiSpace.lg),
              const UiUpdateSection(storeId: 'workout', repo: 'workout.itsash.in'),
              const UiGap(UiSpace.lg),
              const UiDeveloperSection(),
            ],
          ),
        );
      },
    );
  }
}
