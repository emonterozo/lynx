import '../enums/app_enums.dart';

class CycleUtils {
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static DateTime addMonths(DateTime date, int months) {
    int year = date.year;
    int month = date.month + months;

    year += (month - 1) ~/ 12;
    month = (month - 1) % 12 + 1;

    int day = date.day;

    int lastDayOfMonth = DateTime(year, month + 1, 0).day;
    if (day > lastDayOfMonth) day = lastDayOfMonth;

    return DateTime(year, month, day);
  }

  static Map<String, DateTime> getCycleRange({
    required DateTime baseDate,
    required DateTime now,
    required CycleType cycleType,
  }) {
    DateTime start = baseDate;

    if (cycleType == CycleType.weekly) {
      while (start.add(const Duration(days: 7)).isBefore(now)) {
        start = start.add(const Duration(days: 7));
      }

      final cycleStart = startOfDay(start);
      final cycleEnd = endOfDay(start.add(const Duration(days: 7)));

      return {"start": cycleStart, "end": cycleEnd};
    }

    if (cycleType == CycleType.monthly) {
      while (addMonths(start, 1).isBefore(now)) {
        start = addMonths(start, 1);
      }

      final cycleStart = startOfDay(start);
      final cycleEnd = endOfDay(addMonths(start, 1));

      return {"start": cycleStart, "end": cycleEnd};
    }

    return {"start": startOfDay(baseDate), "end": endOfDay(baseDate)};
  }
}
