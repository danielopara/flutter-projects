final class Day(final int year, final int month, final int day)
    implements Comparable<Day> {
  this : assert(month >= 1 && month <= 12), assert(day >= 1 && day <= 31);

  factory from(DateTime dt) => Day(dt.year, dt.month, dt.day);

  DateTime get _utc => DateTime.utc(year, month, day);

  int get weekday => _utc.weekday;
  Day previous() => Day.from(DateTime.utc(year, month, day - 1));
  Day next() => Day.from(DateTime.utc(year, month, day + 1));

  /// Whole days from this day to [other] (negative if other is earlier).
  int daysUntil(Day other) => other._utc.difference(_utc).inDays;

  @override
  bool operator ==(Object other) =>
      other is Day &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

DateTime dateOnly(DateTime dt) => DateTime.utc(dt.year, dt.month, dt.day);
