import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_frequency.dart';
import 'package:habit_tracker/features/habits/domain/habit_rules.dart';

void main() {
  Habit habit(HabitFrequency frequency) => Habit(
    id: 'h',
    name: 'Read',
    frequency: frequency,
    createdAt: DateTime(2026, 12, 1),
  );

  List<CheckIn> on(List<int> days, {String habitId = 'h'}) => [
    for (final d in days)
      CheckIn(habitId: habitId, date: DateTime(2026, 12, d)),
  ];

  group('streak', () {
    test('counts consecutive days checked in', () {
      final s = streak(
        habit(const Daily()),
        on([1, 2, 3]),
        DateTime(2026, 12, 3),
      );
      expect(s, (current: 3, longest: 3));
    });

    test('a missed day resets the current streak but not the best', () {
      final s = streak(
        habit(const Daily()),
        on([1, 2, 3, 5, 6]),
        DateTime(2026, 12, 6),
      );
      expect(s, (current: 2, longest: 3));
    });

    test('today not done yet keeps the streak going', () {
      final s = streak(habit(const Daily()), on([1, 2]), DateTime(2026, 12, 3));
      expect(s, (current: 2, longest: 2));
    });

    test("ignores other habits' check-ins", () {
      final s = streak(
        habit(const Daily()),
        on([1, 2], habitId: 'other'),
        DateTime(2026, 12, 2),
      );
      expect(s, (current: 0, longest: 0));
    });

    test('only counts the chosen weekdays', () {
      // 2026-12-01 is a Tuesday; due on Tuesdays and Thursdays.
      final s = streak(
        habit(OnWeekdays({DateTime.tuesday, DateTime.thursday})),
        on([1, 3, 8]),
        DateTime(2026, 12, 9),
      );
      expect(s, (current: 3, longest: 3));
    });
  });

  test('isDue is false before the habit was created', () {
    expect(isDue(habit(const Daily()), DateTime(2026, 11, 30)), isFalse);
    expect(isDue(habit(const Daily()), DateTime(2026, 12, 1)), isTrue);
  });
}
