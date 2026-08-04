import 'package:intl/intl.dart';

import '../data/models/panjika_event_item.dart';

class AgeCalculatorService {
  AgeCalculatorService._();

  static final instance = AgeCalculatorService._();

  AgeBreakdown calculate({
    required DateTime birthDate,
    DateTime? onDate,
  }) {
    final end = onDate ?? DateTime.now();
    final birth = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final target = DateTime(end.year, end.month, end.day);
    if (target.isBefore(birth)) {
      return const AgeBreakdown(
        years: 0,
        months: 0,
        days: 0,
        weeks: 0,
        weekDays: 0,
        totalDays: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
        nextBirthdayMonths: 0,
        nextBirthdayDays: 0,
        nextBirthdayWeekday: '',
      );
    }

    var years = target.year - birth.year;
    var months = target.month - birth.month;
    var days = target.day - birth.day;
    if (days < 0) {
      months -= 1;
      final prevMonth = DateTime(target.year, target.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    final totalDays = target.difference(birth).inDays;
    final weeks = totalDays ~/ 7;
    final weekDays = totalDays % 7;
    final duration = target.difference(birth);
    final hours = duration.inHours;
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds;

    var nextBirthday = DateTime(target.year, birth.month, birth.day);
    if (!nextBirthday.isAfter(target)) {
      nextBirthday = DateTime(target.year + 1, birth.month, birth.day);
    }
    final untilBirthday = nextBirthday.difference(target);
    var nextMonths = 0;
    var nextDays = untilBirthday.inDays;
    var cursor = target;
    while (cursor.isBefore(nextBirthday)) {
      final nextMonth = DateTime(cursor.year, cursor.month + 1, cursor.day);
      if (nextMonth.isAfter(nextBirthday)) break;
      nextMonths += 1;
      cursor = nextMonth;
    }
    nextDays = nextBirthday.difference(cursor).inDays;

    return AgeBreakdown(
      years: years,
      months: months,
      days: days,
      weeks: weeks,
      weekDays: weekDays,
      totalDays: totalDays,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      nextBirthdayMonths: nextMonths,
      nextBirthdayDays: nextDays,
      nextBirthdayWeekday: DateFormat('EEEE').format(nextBirthday),
    );
  }
}
