import 'package:budgetti/models/period.dart';
import 'package:flutter_test/flutter_test.dart';

/// The transaction filter's default period: the year so far. Its end is a
/// calendar day the date range picker has to accept as an initial range, and
/// that picker's last selectable day is today — so the end is never after it.
void main() {
  group('defaultFilterRange', () {
    test('runs from 1 January to the very end of today', () {
      final r = defaultFilterRange(DateTime(2026, 12, 14, 18, 55));

      expect(r.start, DateTime(2026, 1, 1));
      expect(r.end, DateTime(2026, 12, 14, 23, 59, 59, 999));
    });

    test('its end is never after today, whatever today is', () {
      final days = [
        DateTime(2026, 1, 1), // the first day of a year: one-day range
        DateTime(2026, 1, 1, 0, 0, 1),
        DateTime(2028, 2, 29, 12), // a leap day
        DateTime(2026, 6, 30, 23, 59, 59),
        DateTime(2026, 12, 14, 18, 55),
        DateTime(2026, 12, 31), // the last day of a year
        DateTime(2026, 12, 31, 23, 59, 59, 999),
        DateTime(2027, 1, 1),
      ];
      for (final now in days) {
        final r = defaultFilterRange(now);
        final today = DateTime(now.year, now.month, now.day);
        final endDay = DateTime(r.end.year, r.end.month, r.end.day);

        // The picker compares calendar days.
        expect(endDay.isAfter(today), isFalse, reason: 'end after today for $now');
        expect(endDay, today, reason: 'the range stops short of today for $now');
        expect(r.start.isAfter(r.end), isFalse, reason: 'start after end for $now');
      }
    });
  });
}
