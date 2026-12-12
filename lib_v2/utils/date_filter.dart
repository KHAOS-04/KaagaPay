import 'package:intl/intl.dart';

import 'format.dart';

// The period that Home (and later Analytics) shows.
// ChooseMonthScreen changes it; screens read it when they load().
//
// "from" is the first moment that counts and "to" is the first moment that
// no longer counts. A query uses: date >= from AND date < to.
// Example for June 2026: from = Jun 1 00:00, to = Jul 1 00:00.
class DateFilter {
  static DateTime from = DateTime(DateTime.now().year, DateTime.now().month);
  static DateTime to = DateTime(DateTime.now().year, DateTime.now().month + 1);
  static String label = _monthLabel(DateTime.now());

  static String _monthLabel(DateTime date) {
    return DateFormat('MMMM y').format(date).toUpperCase(); // "JUNE 2026"
  }

  // One whole month, for example June 2026.
  static void setMonth(int year, int month) {
    from = DateTime(year, month);
    to = DateTime(year, month + 1); // DateTime turns month 13 into January
    label = _monthLabel(from);
  }

  // From the start of firstDay to the end of lastDay (both days count).
  static void setRange(DateTime firstDay, DateTime lastDay) {
    from = DateTime(firstDay.year, firstDay.month, firstDay.day);
    to = DateTime(lastDay.year, lastDay.month, lastDay.day + 1);
    label =
        '${formatDate(toIsoText(from))} - '
                '${formatDate(toIsoText(lastDay))}'
            .toUpperCase(); // "JUN 1, 2026 - JUN 15, 2026"
  }

  // The last few weeks, up to the end of today.
  static void setLastWeeks(int weeks) {
    final now = DateTime.now();
    to = DateTime(now.year, now.month, now.day + 1);
    from = DateTime(now.year, now.month, now.day + 1 - weeks * 7);
    label = weeks == 1 ? 'LAST WEEK' : 'LAST $weeks WEEKS';
  }

  // Everything since the year 2000.
  static void setAllTime() {
    from = DateTime(2000);
    to = DateTime(2100);
    label = 'ALL TIME';
  }

  // True when the filter is exactly one whole month (used to highlight
  // the month chip when ChooseMonthScreen opens).
  static bool get isWholeMonth {
    return from.day == 1 &&
        from.hour == 0 &&
        to == DateTime(from.year, from.month + 1);
  }
}
