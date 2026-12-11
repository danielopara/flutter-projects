sealed class HabitFrequency {
  const HabitFrequency();
}

final class const Daily() extends HabitFrequency {}

final class OnWeekdays(final Set<int> days) extends HabitFrequency {
  this
    : assert(days.isNotEmpty, 'Pick at least one day'),
      assert(
        days.every((d) => d >= 1 && d <= 7),
        'Weekdays must be between 1 and 7',
      );
}

final class const TimesPerWeek(final int count) extends HabitFrequency {
  this : assert(count >= 1 && count <= 7, 'Count must be between 1 and 7');
}
