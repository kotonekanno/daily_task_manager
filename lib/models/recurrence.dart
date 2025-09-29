import 'package:flutter/foundation.dart';

enum RecurrenceType {
  weekly, // every week on weekday(s)
  monthlyNthWeekday, // e.g. 2nd Monday
  monthlyDate, // e.g. 15th every month
}

class Recurrence {
  RecurrenceType type;
  List<int>? weekdays; // weekly: 1(Mon)..7(Sun)
  int? nth; // monthlyNthWeekday: nth 1..5 or -1
  int? weekday; // monethlyNthWeekday: weekday 1..7
  // monthlyDate: date 1..31
  int? dayOfMonth; //monthlyDate: date 1..31

  Recurrence.weekly(List<int> weekdays)
      : type = RecurrenceType.weekly,
        weekdays = weekdays,
        nth = null,
        weekday = null,
        dayOfMonth = null;

  Recurrence.monthlyNthWeekday({required int nth, required int weekday})
      : type = RecurrenceType.monthlyNthWeekday,
        nth = nth,
        weekday = weekday,
        weekdays = null,
        dayOfMonth = null;

  Recurrence.monthlyDate(int day)
      : type = RecurrenceType.monthlyDate,
        dayOfMonth = day,
        weekdays = null,
        nth = null,
        weekday = null;

  bool appliesTo(DateTime date) {
    // date is local date
    if (type == RecurrenceType.weekly) {
      return weekdays?.contains(date.weekday) ?? false;
    } else if (type == RecurrenceType.monthlyDate) {
      return date.day == dayOfMonth;
    } else if (type == RecurrenceType.monthlyNthWeekday) {
      if (weekday == null || nth == null) return false;
      // find nth weekday of month for date.month
      final firstOfMonth = DateTime(date.year, date.month, 1);
      // find first occurrence of weekday in month
      int diff = (weekday! - firstOfMonth.weekday);
      if (diff < 0) diff += 7;
      DateTime firstWeekday = firstOfMonth.add(Duration(days: diff));
      if (nth! > 0) {
        DateTime nthDate = firstWeekday.add(Duration(days: 7 * (nth! - 1)));
        return date.year == nthDate.year && date.month == nthDate.month && date.day == nthDate.day;
      } else if (nth == -1) {
        // last weekday of month
        final nextMonthFirst = DateTime(date.year, date.month + 1, 1);
        DateTime lastDay = nextMonthFirst.subtract(Duration(days: 1));
        // go back to the weekday
        int back = (lastDay.weekday - weekday!) % 7;
        if (back < 0) back += 7;
        DateTime lastWeekday = lastDay.subtract(Duration(days: back));
        return date.year == lastWeekday.year && date.month == lastWeekday.month && date.day == lastWeekday.day;
      }
    }
    return false;
  }

  factory Recurrence.fromJson(Map<String, dynamic> json) {
    final t = json['type'] as String;
    if (t == 'weekly') {
      return Recurrence.weekly(List<int>.from(json['weekdays'] as List));
    } else if (t == 'monthlyDate') {
      return Recurrence.monthlyDate(json['dayOfMonth'] as int);
    } else {
      return Recurrence.monthlyNthWeekday(nth: json['nth'] as int, weekday: json['weekday'] as int);
    }
  }

  Map<String, dynamic> toJson() {
    if (type == RecurrenceType.weekly) {
      return {'type': 'weekly', 'weekdays': weekdays};
    } else if (type == RecurrenceType.monthlyDate) {
      return {'type': 'monthlyDate', 'dayOfMonth': dayOfMonth};
    } else {
      return {'type': 'monthlyNthWeekday', 'nth': nth, 'weekday': weekday};
    }
  }
}
