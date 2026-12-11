import 'package:habit_tracker/core/day.dart';

class CheckIn {
  final String habitId;
  final DateTime date;

  CheckIn({required this.habitId, required DateTime date})
    : date = dateOnly(date);
}
