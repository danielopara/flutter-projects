import 'package:drift/drift.dart';
import 'package:habit_tracker/data/database.dart';
import 'package:habit_tracker/data/habits_dao.dart';
import 'package:habit_tracker/features/habits/domain/check_in.dart';
import 'package:habit_tracker/features/habits/domain/habit.dart';
import 'package:habit_tracker/features/habits/domain/habit_frequency.dart';

class HabitRepository {
  HabitRepository(this._dao);
  final HabitsDao _dao;

  Stream<List<Habit>> watchHabits() =>
      _dao.watchHabits().map((rows) => rows.map(_toHabit).toList());

  Future<void> addHabit(Habit habit) {
    final (type, value) = _frequencyToColumns(habit.frequency);
    return _dao.insertHabit(
      HabitsCompanion.insert(
        id: habit.id,
        name: habit.name,
        frequencyType: type,
        frequencyValue: Value(value),
        createdAt: habit.createdAt,
      ),
    );
  }

  Future<void> deleteHabit(String id) => _dao.deleteHabit(id);

  Stream<List<CheckIn>> watchCheckIns(String habitId) => _dao
      .watchCheckIns(habitId)
      .map(
        (rows) => rows
            .map((r) => CheckIn(habitId: r.habitId, date: _fromDayKey(r.day)))
            .toList(),
      );

  Future<void> setDone(String habitId, DateTime day, {required bool done}) =>
      done
      ? _dao.addCheckIn(habitId, _toDayKey(day))
      : _dao.removeCheckIn(habitId, _toDayKey(day));

  Habit _toHabit(HabitRow row) => Habit(
    id: row.id,
    name: row.name,
    frequency: _columnsToFrequency(row.frequencyType, row.frequencyValue),
    createdAt: row.createdAt,
  );

  (String, String?) _frequencyToColumns(HabitFrequency f) => switch (f) {
    Daily() => ('daily', null),
    OnWeekdays(:final days) => ('weekdays', (days.toList()..sort()).join(',')),
    TimesPerWeek(:final count) => ('timesPerWeek', '$count'),
  };

  HabitFrequency _columnsToFrequency(String type, String? value) =>
      switch (type) {
        'daily' => const Daily(),
        'weekdays' => OnWeekdays(value!.split(',').map(int.parse).toSet()),
        'timesPerWeek' => TimesPerWeek(int.parse(value!)),
        _ => throw StateError('Unknown habit frequency type: $type'),
      };

  int _toDayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  DateTime _fromDayKey(int k) {
    return DateTime.utc(k ~/ 10000, (k ~/ 100) % 100, k % 100);
  }
}
