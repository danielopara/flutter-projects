import 'package:drift/drift.dart';

import 'database.dart';
import 'tables.dart';

part 'habits_dao.g.dart';

@DriftAccessor(tables: [Habits, CheckIns])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  HabitsDao(super.db);

  Stream<List<HabitRow>> watchHabits() =>
      (select(habits)..orderBy([(h) => OrderingTerm.asc(h.createdAt)])).watch();

  Future<void> insertHabit(HabitsCompanion row) => into(habits).insert(row);

  Future<void> deleteHabit(String id) =>
      (delete(habits)..where((h) => h.id.equals(id))).go();

  Stream<List<CheckInRow>> watchCheckIns(String habitId) =>
      (select(checkIns)..where((c) => c.habitId.equals(habitId))).watch();

  /// Tick a day. Tapping twice is safely ignored.
  Future<void> addCheckIn(String habitId, int day) => into(checkIns).insert(
    CheckInsCompanion.insert(habitId: habitId, day: day),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> removeCheckIn(String habitId, int day) => (delete(
    checkIns,
  )..where((c) => c.habitId.equals(habitId) & c.day.equals(day))).go();
}
