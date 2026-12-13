/// Training variant profile selecting exercise programming, coaching cues,
/// recomposition guardrails, and accent palette.
enum WorkoutProfile {
  male(label: 'Male', tagline: 'Upper-chest contour, compound fat loss & strength', themeLabel: 'Electric Volt'),
  female(label: 'Female', tagline: 'Glute triad, lower-body sculpt, posture & bone density', themeLabel: 'Rose Pink');

  const WorkoutProfile({required this.label, required this.tagline, required this.themeLabel});

  final String label;
  final String tagline;
  final String themeLabel;

  bool get isFemale => this == WorkoutProfile.female;

  static WorkoutProfile? byName(String? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}
