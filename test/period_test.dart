import 'package:budgetti/models/period.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Movimenti period is a calendar month. The current month stops at the end
/// of today, because the date range picker's last selectable day is today and it
/// asserts on an initial range past it.
void main() {
  final dec14 = DateTime(2026, 12, 14, 18, 55);

  group('monthRange', () {
    test(
      'a past month runs from its 1st to the last millisecond of its last day',
      () {
        final r = monthRange(DateTime(2026, 11), dec14);

        expect(r.start, DateTime(2026, 11, 1));
        expect(r.end, DateTime(2026, 11, 30, 23, 59, 59, 999));
      },
    );

    test('February knows its length, leap or not', () {
      final later = DateTime(2029, 3, 5);
      expect(monthRange(DateTime(2028, 2), later).end.day, 29);
      expect(monthRange(DateTime(2027, 2), later).end.day, 28);
    });

    test(
      'the current month ends at the very end of today, not of the month',
      () {
        final r = monthRange(DateTime(2026, 12), dec14);

        expect(r.start, DateTime(2026, 12, 1));
        expect(r.end, DateTime(2026, 12, 14, 23, 59, 59, 999));
      },
    );

    test('a month that has not begun is the current one: never past today', () {
      final r = monthRange(DateTime(2027, 3, 9), dec14);

      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2026, 12, 14, 23, 59, 59, 999));
    });

    test('its end is never after today, whatever today and the month are', () {
      final days = [
        DateTime(2026, 1, 1), // the first day of a year: a one-day range
        DateTime(2026, 1, 1, 0, 0, 1),
        DateTime(2028, 2, 29, 12), // a leap day
        DateTime(2026, 6, 30, 23, 59, 59),
        dec14,
        DateTime(2026, 12, 31), // the last day of a year
        DateTime(2026, 12, 31, 23, 59, 59, 999),
        DateTime(2027, 1, 1),
      ];
      for (final now in days) {
        final today = DateTime(now.year, now.month, now.day);
        for (final month in [
          DateTime(now.year - 1, 12),
          DateTime(now.year, now.month),
          DateTime(now.year, now.month + 1),
          DateTime(now.year + 1, 1),
        ]) {
          final r = monthRange(month, now);
          final endDay = DateTime(r.end.year, r.end.month, r.end.day);

          // The picker compares calendar days.
          expect(
            endDay.isAfter(today),
            isFalse,
            reason: 'end after today for $month at $now',
          );
          expect(
            r.start.isAfter(r.end),
            isFalse,
            reason: 'start after end for $month at $now',
          );
        }
      }
    });
  });

  group('defaultFilterRange', () {
    test('is the current month so far', () {
      final r = defaultFilterRange(dec14);

      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2026, 12, 14, 23, 59, 59, 999));
    });

    test('on the first day of a year it is that one day', () {
      final r = defaultFilterRange(DateTime(2027, 1, 1, 9));

      expect(r.start, DateTime(2027, 1, 1));
      expect(r.end, DateTime(2027, 1, 1, 23, 59, 59, 999));
    });
  });

  group('monthOf', () {
    test('names the month a range is exactly', () {
      expect(
        monthOf(monthRange(DateTime(2026, 11), dec14), dec14),
        DateTime(2026, 11),
      );
      expect(monthOf(defaultFilterRange(dec14), dec14), DateTime(2026, 12));
    });

    test('is null for a range that is not a whole month', () {
      expect(monthOf((start: DateTime(2026, 1, 1), end: dec14), dec14), isNull);
      expect(
        monthOf((
          start: DateTime(2026, 11, 2),
          end: DateTime(2026, 11, 30, 23, 59, 59, 999),
        ), dec14),
        isNull,
      );
    });

    test(
      'yesterday\'s current-month range is not today\'s: the range is stale',
      () {
        final yesterday = defaultFilterRange(DateTime(2026, 12, 13));

        expect(monthOf(yesterday, dec14), isNull);
      },
    );
  });

  group('stepMonth', () {
    test('goes back and forward by whole months, across a year', () {
      expect(stepMonth(DateTime(2026, 1), -1, dec14), DateTime(2025, 12));
      expect(stepMonth(DateTime(2025, 12), 1, dec14), DateTime(2026, 1));
    });

    test('never goes past the current month', () {
      expect(stepMonth(DateTime(2026, 12), 1, dec14), DateTime(2026, 12));
      expect(stepMonth(DateTime(2026, 11), 5, dec14), DateTime(2026, 12));
    });
  });

  group('rulerMonths', () {
    test('the five months ending at the current one, oldest first', () {
      expect(rulerMonths(DateTime(2026, 12), dec14), [
        DateTime(2026, 8),
        DateTime(2026, 9),
        DateTime(2026, 10),
        DateTime(2026, 11),
        DateTime(2026, 12),
      ]);
    });

    test('the window crosses a year', () {
      expect(rulerMonths(DateTime(2026, 2), DateTime(2026, 2, 3)), [
        DateTime(2025, 10),
        DateTime(2025, 11),
        DateTime(2025, 12),
        DateTime(2026, 1),
        DateTime(2026, 2),
      ]);
    });

    test(
      'an older month keeps itself in view, two months from the right edge',
      () {
        expect(rulerMonths(DateTime(2026, 8), dec14), [
          DateTime(2026, 6),
          DateTime(2026, 7),
          DateTime(2026, 8),
          DateTime(2026, 9),
          DateTime(2026, 10),
        ]);
      },
    );

    test('a month near the present leaves the window where it is', () {
      expect(
        rulerMonths(DateTime(2026, 11), dec14),
        rulerMonths(DateTime(2026, 12), dec14),
      );
      expect(
        rulerMonths(DateTime(2026, 10), dec14),
        rulerMonths(DateTime(2026, 12), dec14),
      );
    });
  });
}
