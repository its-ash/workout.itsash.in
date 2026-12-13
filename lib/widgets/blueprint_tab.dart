import 'package:flutter/material.dart';
import 'package:theme/theme.dart';

import '../app_state.dart';
import '../core/blueprint.dart';
import '../state/interval_timer.dart';
import '../theme/bento_palette.dart';
import 'bento_widgets.dart';

/// Clean obsidian dark + Volt Plan tab: segmented pill bar (`Schedule | Cycle | Rules`),
/// dark list cards, and 2x2 dark guardrail metric tiles (Screen 3 style).
class BlueprintTab extends StatefulWidget {
  const BlueprintTab({
    super.key,
    required this.state,
    required this.onSelectDayCode,
    required this.onSelectWeek,
    required this.onOpenCardio,
    required this.onOpenSplitPicker,
  });

  final AppState state;
  final ValueChanged<String> onSelectDayCode;
  final ValueChanged<int> onSelectWeek;
  final ValueChanged<IntervalTimer> onOpenCardio;
  final VoidCallback onOpenSplitPicker;

  @override
  State<BlueprintTab> createState() => _BlueprintTabState();
}

class _BlueprintTabState extends State<BlueprintTab> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.state.store;
    final profile = store.profile;
    final split = store.split;
    final b = BentoPalette.of(context);
    final t = context.text;
    final schedule = scheduleForSplit(split, profile: profile);
    final weeks = cycleWeeksFor(profile);
    final rules = executionRulesFor(profile);
    final guardrails = recompGuardrailsFor(profile);
    final todayWeekday = DateTime.now().weekday;

    final tabs = <(int, String)>[(0, 'Schedule'), if (split.hasWeeklyCycle) (1, 'Cycle'), (2, 'Rules')];
    final activeTab = tabs.any((e) => e.$1 == _section) ? _section : 0;

    return UiColumn(
      gap: UiSpace.lg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Screen 3 style pill tab row (solid Volt active pill)
        Row(
          children: [
            for (var i = 0; i < tabs.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Material(
                  color: activeTab == tabs[i].$1 ? b.volt.fill : b.card,
                  shape: StadiumBorder(
                    side: BorderSide(color: activeTab == tabs[i].$1 ? Colors.transparent : b.hairline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => _section = tabs[i].$1),
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(
                          tabs[i].$2,
                          style: t.labelLarge?.copyWith(
                            color: activeTab == tabs[i].$1 ? b.volt.ink : b.inkMuted,
                            fontWeight: activeTab == tabs[i].$1 ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),

        if (activeTab == 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '7-day master schedule',
                      style: t.titleMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
                    ),
                  ),
                  InkWell(
                    onTap: widget.onOpenSplitPicker,
                    child: Text(
                      split.shortLabelFor(profile),
                      style: t.labelMedium?.copyWith(
                        color: context.colors.isDark ? b.volt.fill : b.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              UiColumn(
                gap: 8,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in schedule)
                    _ScheduleCard(
                      day: day,
                      isToday: day.weekdayNumber == todayWeekday,
                      isCompleted:
                          day.dayCode != null &&
                          store.currentWeekSessions.any(
                            (s) => s.dayCode == day.dayCode && store.isSessionCompleted(s.id),
                          ),
                      onTap: day.kind == ScheduleKind.lift && day.dayCode != null
                          ? () => widget.onSelectDayCode(day.dayCode!)
                          : day.kind == ScheduleKind.cardio && day.cardioPlanId != null
                          ? () => widget.onOpenCardio(widget.state.timerFor(day.cardioPlanId!))
                          : null,
                    ),
                ],
              ),
            ],
          )
        else if (activeTab == 1 && split.hasWeeklyCycle)
          UiColumn(
            gap: 10,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in weeks)
                _WeekCard(week: w, selected: store.week == w.number, onTap: () => widget.onSelectWeek(w.number)),
            ],
          )
        else
          UiAccordion(
            items: [
              for (final r in rules)
                UiAccordionItem(
                  r.title,
                  subtitle: r.subtitle,
                  Text(r.body, style: t.bodyMedium?.copyWith(color: b.inkMuted)),
                ),
            ],
          ),

        // Compact dark guardrail tiles matching Screen 3 stat cards
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recomposition guardrails',
              style: t.titleMedium?.copyWith(color: b.ink, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            UiResponsiveGrid(
              minItemWidth: 148,
              maxColumns: 2,
              spacing: 10,
              runSpacing: 10,
              equalHeight: true,
              children: [
                _GuardrailTile(item: guardrails[0], icon: Icons.local_fire_department_rounded),
                _GuardrailTile(item: guardrails[1], icon: Icons.restaurant_rounded),
                _GuardrailTile(
                  item: guardrails[2],
                  icon: profile.isFemale ? Icons.wb_sunny_rounded : Icons.egg_alt_rounded,
                ),
                _GuardrailTile(item: guardrails[3], icon: Icons.bedtime_rounded),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.day, required this.isToday, required this.isCompleted, this.onTap});

  final WeeklyScheduleDay day;
  final bool isToday;
  final bool isCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    final icon = switch (day.kind) {
      ScheduleKind.lift => Icons.fitness_center_rounded,
      ScheduleKind.cardio => Icons.directions_run_rounded,
      ScheduleKind.rest => Icons.nightlight_round,
    };

    return BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: isToday ? b.volt.fill : b.hairline,
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Text(
              day.weekday.toUpperCase(),
              style: t.labelMedium?.copyWith(color: isToday ? b.volt.fill : b.inkMuted, fontWeight: FontWeight.w800),
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isToday ? b.volt.fill : b.neutralCard,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: isToday ? b.volt.ink : b.volt.fill),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.title,
                  style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                ),
                Text(
                  day.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: b.inkMuted),
                ),
              ],
            ),
          ),
          if (isCompleted)
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, color: b.volt.ink, size: 16),
            )
          else if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: b.inkSubtle, size: 20),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week, required this.selected, required this.onTap});

  final CycleWeek week;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.all(14),
      borderColor: selected ? b.volt.fill : b.hairline,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? b.volt.fill : b.neutralCard,
              borderRadius: BorderRadius.circular(BentoRadius.pill),
            ),
            child: Text(
              '${week.code} · ${week.shortName}',
              style: t.labelSmall?.copyWith(color: selected ? b.volt.ink : b.ink, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  week.title,
                  style: t.titleSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700),
                ),
                Text(
                  week.repScheme,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: b.inkMuted),
                ),
              ],
            ),
          ),
          if (selected)
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: b.volt.fill, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, color: b.volt.ink, size: 16),
            ),
        ],
      ),
    );
  }
}

class _GuardrailTile extends StatelessWidget {
  const _GuardrailTile({required this.item, required this.icon});

  final RecompGuardrail item;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final b = BentoPalette.of(context);
    final t = context.text;
    return BentoCard(
      color: b.card,
      radius: BentoRadius.row,
      padding: const EdgeInsets.all(14),
      borderColor: b.hairline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 20, color: context.colors.isDark ? b.volt.fill : b.ink),
          const SizedBox(height: 8),
          Text(
            item.value,
            style: t.titleLarge?.copyWith(
              color: b.ink,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: t.labelSmall?.copyWith(color: b.inkMuted, fontWeight: FontWeight.w700),
          ),
          Text(
            item.detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.bodySmall?.copyWith(color: b.inkSubtle, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
