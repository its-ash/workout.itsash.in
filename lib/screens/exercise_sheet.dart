import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../core/sessions.dart';
import '../data/demos.dart';
import '../widgets/demo_gif.dart';

/// Demo GIF, structured prescription, coaching cue, target muscles, and
/// step-by-step instructions (English or Hindi) for one exercise.
class ExerciseSheet extends StatefulWidget {
  const ExerciseSheet({super.key, required this.exercise, required this.demo, required this.attribution});

  final WorkoutExercise exercise;
  final Demo demo;
  final String attribution;

  static Future<void> show(
    BuildContext context, {
    required WorkoutExercise exercise,
    required Demo demo,
    required String attribution,
  }) => UiSheet.show<void>(
    context,
    title: exercise.name,
    subtitle: exercise.summaryPlan,
    child: ExerciseSheet(exercise: exercise, demo: demo, attribution: attribution),
    actions: [
      Builder(builder: (context) => UiButton('Done', expand: true, onPressed: () => Navigator.of(context).pop())),
    ],
  );

  @override
  State<ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends State<ExerciseSheet> {
  String _lang = 'en';

  @override
  Widget build(BuildContext context) {
    final demo = widget.demo;
    final ex = widget.exercise;
    final c = context.colors;
    final t = context.text;
    final steps = demo.steps[_lang] ?? demo.steps['en'] ?? const <String>[];
    final muscles = {demo.target, ...demo.secondary};

    return UiColumn(
      gap: UiSpace.lg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DemoGif(demo.gif, radius: UiRadius.lg, semanticLabel: '${ex.name} demo'),
          ),
        ),
        if (ex.cue.isNotEmpty || ex.finisher != null)
          UiSurface(
            padding: const EdgeInsets.all(UiSpace.md),
            color: c.accentSoft,
            radius: UiRadius.md,
            child: UiColumn(
              gap: UiSpace.xs,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ex.finisher != null) UiStatusPill(ex.finisher!, status: UiStatus.warning, icon: Icons.bolt_rounded),
                if (ex.cue.isNotEmpty)
                  UiRow(
                    gap: UiSpace.sm,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.tips_and_updates_outlined, size: 16, color: c.onAccentSoft),
                      ),
                      Expanded(
                        child: Text(ex.cue, style: t.bodyMedium?.copyWith(color: c.onAccentSoft)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        Wrap(
          spacing: UiSpace.xs,
          runSpacing: UiSpace.xs,
          children: [
            UiTag(demo.equipment, icon: Icons.fitness_center_rounded),
            for (final m in muscles) UiTag(m, status: m == demo.target ? UiStatus.accent : null),
          ],
        ),
        if (steps.isNotEmpty) ...[
          UiRow(
            children: [
              Expanded(child: Text('How to perform', style: t.titleMedium)),
              if ((demo.steps['hi'] ?? const []).isNotEmpty)
                UiSegmentedControl<String>(
                  const [UiSegment('en', label: 'English'), UiSegment('hi', label: 'हिन्दी')],
                  value: _lang,
                  size: UiSize.sm,
                  onChanged: (v) => setState(() => _lang = v),
                ),
            ],
          ),
          UiColumn(
            gap: UiSpace.sm,
            children: [
              for (var i = 0; i < steps.length; i++)
                UiRow(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  gap: UiSpace.md,
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}.',
                        style: t.labelLarge?.copyWith(
                          color: c.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(child: Text(steps[i], style: t.bodyMedium)),
                  ],
                ),
            ],
          ),
        ],
        if (widget.attribution.isNotEmpty) Text('Demo ${widget.attribution}', style: t.bodySmall),
      ],
    );
  }
}
