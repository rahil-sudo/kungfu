// lib/core/utils/date_formatter.dart
// DragonFist — Date/time formatting utilities using intl package.

import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static final _dayMonth = DateFormat('dd MMM');
  static final _dayMonthYear = DateFormat('dd MMM yyyy');
  static final _monthYear = DateFormat('MMM yyyy');
  static final _fullDate = DateFormat('EEEE, dd MMMM yyyy');
  static final _time = DateFormat('hh:mm a');
  static final _apiDate = DateFormat('yyyy-MM-dd');
  static final _monthKey = DateFormat('yyyy-MM');

  /// e.g. "03 May"
  static String dayMonth(DateTime dt) => _dayMonth.format(dt);

  /// e.g. "03 May 2026"
  static String dayMonthYear(DateTime dt) => _dayMonthYear.format(dt);

  /// e.g. "May 2026"
  static String monthYear(DateTime dt) => _monthYear.format(dt);

  /// e.g. "Sunday, 03 May 2026"
  static String fullDate(DateTime dt) => _fullDate.format(dt);

  /// e.g. "06:00 PM"
  static String time(DateTime dt) => _time.format(dt);

  /// e.g. "2026-05-03" — for Supabase date keys
  static String apiDate(DateTime dt) => _apiDate.format(dt);

  /// e.g. "2026-05" — for fee month keys
  static String monthKey(DateTime dt) => _monthKey.format(dt);

  /// Parse "yyyy-MM-dd" to DateTime (returns UTC midnight).
  static DateTime parseApiDate(String s) => DateTime.parse(s);

  /// Returns an abbreviated day name: Mon, Tue, …
  static String shortWeekday(DateTime dt) =>
      DateFormat('EEE').format(dt);

  /// Checks if two DateTimes fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
