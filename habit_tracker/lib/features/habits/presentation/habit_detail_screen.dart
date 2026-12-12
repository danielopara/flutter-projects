import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/day.dart';
import '../../../data/providers.dart';
import '../domain/habit_frequency.dart';
import '../domain/habit_rules.dart';

const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dateOnly(DateTime.now());

    final habit = ref
        .watch(habitsProvider)
        .value
        ?.where((h) => h.id == id)
        .firstOrNull;

    if (habit == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final ticks = ref.watch(checkInsProvider(id)).value ?? const [];
    final doneDays = {for (final c in ticks) c.date};
    final s = streak(habit, ticks, today);

    final start = today.subtract(Duration(days: today.weekday - 1 + 28));
    final days = [for (var i = 0; i < 35; i++) start.add(Duration(days: i))];
    final created = dateOnly(habit.createdAt);

    return Scaffold(
      appBar: AppBar(title: Text(habit.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _describe(habit.frequency),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatCard(label: 'Current', value: '${s.current}'),
              const SizedBox(width: 8),
              _StatCard(label: 'Best', value: '${s.longest}'),
              const SizedBox(width: 8),
              _StatCard(label: 'Total', value: '${ticks.length}'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Last 5 weeks', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final l in _dayLetters)
                Expanded(child: Center(child: Text(l))),
            ],
          ),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final d in days)
                _DayCell(
                  day: d,
                  done: doneDays.contains(d),
                  due: isDue(habit, d) && habit.frequency is! TimesPerWeek,
                  enabled: !d.isAfter(today) && !d.isBefore(created),
                  onTap: () => ref
                      .read(habitRepositoryProvider)
                      .setDone(id, d, done: !doneDays.contains(d)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _describe(HabitFrequency f) => switch (f) {
  Daily() => 'Every day',
  OnWeekdays(:final days) =>
    'On ${(days.toList()..sort()).map((d) => _dayLetters[d - 1]).join(' ')}',
  TimesPerWeek(:final count) => '$count times a week',
};

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.done,
    required this.due,
    required this.enabled,
    required this.onTap,
  });

  final DateTime day;
  final bool done;
  final bool due;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final (Color? fill, Color? text) = switch ((done, due, enabled)) {
      (true, _, _) => (Colors.green, Colors.white),
      (false, true, true) => (Colors.red.withValues(alpha: 0.25), null),
      (false, true, false) => (
        Colors.red.withValues(alpha: 0.08),
        colors.outline,
      ),
      (_, _, false) => (null, colors.outline),
      _ => (null, null),
    };

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // color: done ? colors.primary : null,
          // border: (due && !done && enabled)
          //     ? Border.all(color: colors.primary)
          //     : null,
          color: fill,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: text,
            // color: done ? colors.onPrimary : (enabled ? null : colors.outline),
          ),
        ),
      ),
    );
  }
}
