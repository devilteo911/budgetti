/// Date ranges the ledger filters by, as pure functions: [now] comes in, so a
/// test can pin the clock. No Flutter, no I/O.
///
/// A range is calendar days. Entries carry a time of day (bank drafts,
/// same-day manual entries), so a range's end is the last millisecond of its
/// day: an end at midnight would drop that day's entries.
library;

/// The transaction filter's default period: 1 January of [now]'s year up to the
/// end of [now]'s day. It never ends after today because the range picker's
/// last selectable day is today, and it asserts on an initial range past it.
({DateTime start, DateTime end}) defaultFilterRange(DateTime now) => (
      start: DateTime(now.year, 1, 1),
      end: DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
    );
