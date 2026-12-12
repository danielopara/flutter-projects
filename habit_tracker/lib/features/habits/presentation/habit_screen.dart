import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/day.dart';
import 'package:habit_tracker/data/providers.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_rules.dart';
import 'package:material_ui/material_ui.dart';

class HabitScreen extends ConsumerWidget {
  const HabitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Habits')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        child: const Icon(Icons.add),
      ),
      body: switch (habitsAsync) {
        AsyncData(:final value) when value.isEmpty => const _EmptyState(),
        AsyncData(:final value) => ListView.builder(
          itemCount: value.length,
          itemBuilder: (context, index) => HabitTile(habit: value[index]),
        ),
        AsyncError(:final error) => Center(
          child: Text('Something went wrong: $error'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class HabitTile extends ConsumerWidget {
  const HabitTile({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dateOnly(DateTime.now());
    final ticks = ref.watch(checkInsProvider(habit.id)).value ?? const [];

    final doneToday = ticks.any((c) => c.date == today);
    final due = isDue(habit, today);
    final s = streak(habit, ticks, today);

    return Dismissible(
      key: ValueKey(habit.id),
      direction: .endToStart,
      confirmDismiss: (_) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Delete ${habit.name}?'),
          content: const Text("Its history will be deleted too"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
      onDismissed: (_) =>
          ref.read(habitRepositoryProvider).deleteHabit(habit.id),
      child: ListTile(
        title: Text(habit.name),
        onTap: () => context.push('habit/${habit.id}'),
        subtitle: Text(
          due
              ? '🔥 ${s.current} day streak · best ${s.longest}'
              : 'Not due today',
        ),
        trailing: Checkbox(
          value: doneToday,
          onChanged: due
              ? (v) => ref
                    .read(habitRepositoryProvider)
                    .setDone(habit.id, today, done: v ?? false)
              : null,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          const Text('No habits yet'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.push('/add'),
            child: const Text('Add your first habit'),
          ),
        ],
      ),
    );
  }
}
