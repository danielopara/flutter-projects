import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/data/database.dart';
import 'package:habit_tracker/data/habit_repository.dart';
import 'package:habit_tracker/data/habits_dao.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final habitsDaoProvider = Provider<HabitsDao>(
  (ref) => HabitsDao(ref.watch(databaseProvider)),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => HabitRepository(ref.watch(habitsDaoProvider)),
);

final habitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchHabits(),
);

final checkInsProvider = StreamProvider.family<List<CheckIn>, String>(
  (ref, habitId) => ref.watch(habitRepositoryProvider).watchCheckIns(habitId),
);
