import 'package:habit_tracker/core/day.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_frequency.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';

bool isDue(Habit habit, DateTime day) {
  final d = dateOnly(day);

  if (d.isBefore(dateOnly(habit.createdAt))) return false;

  return switch (habit.frequency) {
    Daily() => true,
    OnWeekdays(:final days) => days.contains(d.weekday),
    TimesPerWeek() => true,
  };
}

({int current, int longest}) streak(
  Habit habit,
  List<CheckIn> checkIns,
  DateTime today,
) {
  final t = dateOnly(today);

  final done = {
    for (final c in checkIns)
      if (c.habitId == habit.id) c.date,
  };

  var run = 0;
  var longest = 0;

  for (
    var d = dateOnly(habit.createdAt);
    !d.isAfter(t);
    d = d.add(const Duration(days: 1))
  ) {
    if (!isDue(habit, d)) continue;

    if (done.contains(d)) {
      run++;
      if (run > longest) longest = run;
    } else if (d != t) {
      run = 0;
    }
  }

  return (current: run, longest: longest);
}
