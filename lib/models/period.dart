/// Date ranges the ledger filters by, as pure functions: [now] comes in, so a
/// test can pin the clock. No Flutter, no I/O.
///
/// A range is calendar days. Entries carry a time of day (bank drafts,
/// same-day manual entries), so a range's end is the last millisecond of its
/// day: an end at midnight would drop that day's entries.
library;

/// A calendar month of the ledger: its 1st up to its last day, but never past
/// the end of [now]'s day (the range picker's last selectable day is today, and
/// it asserts on an initial range after it). A month that has not begun is the
/// current one.
({DateTime start, DateTime end}) monthRange(DateTime month, DateTime now) {
  final current = DateTime(now.year, now.month);
  var first = DateTime(month.year, month.month);
  if (first.isAfter(current)) first = current;
  final lastDay = first == current
      ? now.day
      : DateTime(first.year, first.month + 1, 0).day;
  return (
    start: first,
    end: DateTime(first.year, first.month, lastDay, 23, 59, 59, 999),
  );
}

/// The Movimenti default: the current month so far.
({DateTime start, DateTime end}) defaultFilterRange(DateTime now) =>
    monthRange(now, now);

/// The month [range] is exactly (first of the month), or null for any other
/// range: a preset, a picked stretch, or the current month as of another day.
DateTime? monthOf(({DateTime start, DateTime end}) range, DateTime now) {
  final month = DateTime(range.start.year, range.start.month);
  return monthRange(month, now) == range ? month : null;
}

/// [month] moved by [delta] months, never past the current one.
DateTime stepMonth(DateTime month, int delta, DateTime now) {
  final moved = DateTime(month.year, month.month + delta);
  final current = DateTime(now.year, now.month);
  return moved.isAfter(current) ? current : moved;
}

/// The months the ruler shows, oldest first: five, ending at the current one,
/// until [selected] is further back than that: it then keeps itself two months
/// from the right edge, so the ruler can walk back one tap at a time.
List<DateTime> rulerMonths(DateTime selected, DateTime now) {
  final current = DateTime(now.year, now.month);
  final chosen = DateTime(selected.year, selected.month + 2);
  final last = chosen.isAfter(current) ? current : chosen;
  return [for (var i = 4; i >= 0; i--) DateTime(last.year, last.month - i)];
}

/// The periods the filter sheet offers besides picking dates. Each ends at the
/// last millisecond of [now]'s day, which is what the filters store: nothing
/// reaches past today.
enum PeriodPreset {
  thisMonth,
  last7,
  last30,
  thisYear,
  all;

  /// The range this preset is on [now]'s day; null for [all].
  ({DateTime start, DateTime end})? range(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return switch (this) {
      thisMonth => defaultFilterRange(now),
      last7 => (
        start: DateTime(today.year, today.month, today.day - 6),
        end: end,
      ),
      last30 => (
        start: DateTime(today.year, today.month, today.day - 29),
        end: end,
      ),
      thisYear => (start: DateTime(today.year), end: end),
      all => null,
    };
  }
}

/// The preset [range] is on [now]'s day, comparing calendar days only (a
/// picker hands back an end at midnight, the filters keep it at the day's last
/// millisecond); null for any other range, a stretch picked by hand.
PeriodPreset? presetOf(({DateTime start, DateTime end})? range, DateTime now) {
  if (range == null) return PeriodPreset.all;
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  for (final p in PeriodPreset.values) {
    final r = p.range(now);
    if (r != null &&
        sameDay(r.start, range.start) &&
        sameDay(r.end, range.end)) {
      return p;
    }
  }
  return null;
}

/// What the date range picker is opened with. Its last selectable day is
/// today, and it asserts when the range it is handed starts before its first
/// day or ends after its last: the filters' own range ends at today's last
/// millisecond, so it is pulled in rather than handed over as it is.
({DateTime first, DateTime last, ({DateTime start, DateTime end})? initial})
pickerBounds(({DateTime start, DateTime end})? range, DateTime now) {
  final first = DateTime(2020);
  final last = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
  DateTime clamp(DateTime d) =>
      d.isBefore(first) ? first : (d.isAfter(last) ? last : d);
  return (
    first: first,
    last: last,
    initial: range == null
        ? null
        : (start: clamp(range.start), end: clamp(range.end)),
  );
}
