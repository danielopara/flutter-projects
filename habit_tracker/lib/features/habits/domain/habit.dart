import 'package:habit_tracker/features/habits/domain/habit_frequency.dart';

class Habit {
  final String id;
  final String name;
  final HabitFrequency frequency;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.name,
    required this.frequency,
    required this.createdAt,
  });
}
