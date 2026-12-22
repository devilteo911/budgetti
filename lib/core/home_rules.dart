import 'dart:math' as math;

import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/piva.dart';

/// The Home's rules. Pure: no Flutter, no I/O, `today` comes in. The widgets
/// only draw what these return (`test/home_rules_test.dart`).

/// An official deadline this close lights the Partita IVA lamp, and the key
/// says "in N days" rather than the day.
const lampWindowDays = 7;

// ── The lamp ──────────────────────────────────────────────────────────────

/// A place that can have a lamp: the four keys of the Home, the budget, and
/// Impostazioni.
enum LampSection { review, piva, rates, toReceive, budget, settings }

/// What the lamps read. The defaults are "nothing to decide".
class LampFacts {
  const LampFacts({
    this.drafts = 0,
    this.deadlines = const [],
    this.budgetSpent = 0,
    this.budgetLimit = 0,
    this.errorToFix = false,
  });

  /// Bank drafts and unreadable messages waiting in the review inbox.
  final int drafts;

  /// The Partita IVA calendar, every row (paid ones too).
  final List<PivaDeadline> deadlines;
  final double budgetSpent;

  /// 0 = no budget set.
  final double budgetLimit;

  /// Blocked notifications, a missing access, an unreachable server.
  final bool errorToFix;
}

/// Whether [section]'s lamp is lit: only when something needs a decision. Rate
/// and Da ricevere are never lit (they are waited for, not decided), and a
/// deadline that is only an estimate is neutral, near or past.
bool lampLit(LampSection section, LampFacts f, DateTime today) =>
    switch (section) {
      LampSection.review => f.drafts > 0,
      LampSection.piva => f.deadlines.any((d) => deadlineLit(d, today)),
      LampSection.budget => budgetPace(
        f.budgetSpent,
        f.budgetLimit,
        today,
      ).over,
      LampSection.settings => f.errorToFix,
      LampSection.rates || LampSection.toReceive => false,
    };

/// Whether one Partita IVA deadline lights a lamp: the Home key's, the display
/// of the screen and the dot of a row in "Tutte le scadenze" all ask here. An
/// official one past its day (`overdue`) does, and an official one within
/// [lampWindowDays] (`due`); an estimate never does, near or past (`unrecorded`
/// is neutral: most likely paid and never entered), nor does a paid one, one
/// with no day, or one of 0 € ("acconto non dovuto").
bool deadlineLit(PivaDeadline d, DateTime today) {
  if (owed(d) <= 0) return false; // "acconto non dovuto": nothing to pay
  switch (deadlineState(d, today)) {
    case DeadlineState.overdue:
      return true;
    case DeadlineState.due:
      final due = d.dueDate;
      return !d.estimated &&
          due != null &&
          daysBetween(today, due) <= lampWindowDays;
    // going on in instalments is neutral too: nothing is late
    case DeadlineState.paid ||
        DeadlineState.unrecorded ||
        DeadlineState.partial:
      return false;
  }
}

// ── "In arrivo" ───────────────────────────────────────────────────────────

/// How near a deadline reads: past its day, within [lampWindowDays], or later.
enum DeadlineWhen { overdue, soon, later }

DeadlineWhen deadlineWhen(int daysAway) => daysAway < 0
    ? DeadlineWhen.overdue
    : daysAway <= lampWindowDays
    ? DeadlineWhen.soon
    : DeadlineWhen.later;

enum UpcomingKind { deadline, rate }

/// A row of the Home's "In arrivo" panel.
class UpcomingItem {
  const UpcomingItem({
    required this.kind,
    required this.day,
    required this.title,
    required this.amount,
    required this.daysAway,
    this.rateNumber,
    this.rateTotal,
  });

  final UpcomingKind kind;
  final DateTime day;
  final String title;

  /// What leaves the account, positive.
  final double amount;

  /// Whole days from today to [day]; negative once past (an overdue deadline).
  final int daysAway;

  /// "Rata 10 di 12", for a rate.
  final int? rateNumber;
  final int? rateTotal;
}

/// What leaves the accounts next: the unpaid Partita IVA deadlines that have a
/// day (an overdue official one included, an unrecorded estimate not: it was
/// most likely paid) and the next rata of each running plan, earliest first,
/// at most [cap]. A receivable is money coming in and is not here.
List<UpcomingItem> upcoming(
  List<PivaDeadline> deadlines,
  List<Installment> plans,
  DateTime today, {
  int cap = 3,
}) {
  final rows = <UpcomingItem>[
    for (final d in deadlines)
      if (d.dueDate != null &&
          owed(d) > 0 &&
          const [
            DeadlineState.due,
            DeadlineState.overdue,
          ].contains(deadlineState(d, today)))
        UpcomingItem(
          kind: UpcomingKind.deadline,
          day: _dayOf(d.dueDate!),
          title: d.label,
          amount: owed(d),
          daysAway: daysBetween(today, d.dueDate!),
        ),
    for (final p in plans)
      if (p.nextDueDate(today) case final due?)
        UpcomingItem(
          kind: UpcomingKind.rate,
          day: _dayOf(due),
          title: p.description,
          amount: p.nextAmount(today),
          daysAway: daysBetween(today, due),
          rateNumber: p.paidCount(today) + 1,
          rateTotal: p.installmentCount,
        ),
  ];
  // List.sort is not stable: the index breaks a tie, so deadlines stay before
  // plans and each keeps the order it came in.
  final order = {for (var i = 0; i < rows.length; i++) rows[i]: i};
  rows.sort((a, b) {
    final c = a.day.compareTo(b.day);
    return c != 0 ? c : order[a]!.compareTo(order[b]!);
  });
  return rows.take(cap).toList();
}

// ── The Partita IVA key ───────────────────────────────────────────────────

enum PivaKeyKind { none, overdue, soon, later }

typedef PivaKeyState = ({PivaKeyKind kind, int days, DateTime? day});

/// The line under the Partita IVA key: an official deadline past its day, else
/// the nearest unpaid one as "in N days" (within [lampWindowDays], 0 = today) or
/// as its day; nothing when none is unpaid (the same "next" as
/// `nextPivaDeadline` in `piva_rules.dart`). A deadline of 0 € is no payment,
/// here and in the lamp and in [upcoming], as in the reminders. Unlike the lamp, an estimate counts
/// here: the key says what is next, the lamp says what to decide.
PivaKeyState pivaKeyState(List<PivaDeadline> rows, DateTime today) {
  DateTime? next;
  for (final d in rows) {
    final due = d.dueDate;
    if (owed(d) <= 0) continue;
    switch (deadlineState(d, today)) {
      case DeadlineState.overdue:
        return (kind: PivaKeyKind.overdue, days: 0, day: null);
      case DeadlineState.due when due != null:
        final day = _dayOf(due);
        if (next == null || day.isBefore(next)) next = day;
      case DeadlineState.due ||
          DeadlineState.paid ||
          DeadlineState.partial ||
          DeadlineState.unrecorded:
        break;
    }
  }
  if (next == null) return (kind: PivaKeyKind.none, days: 0, day: null);
  final days = daysBetween(today, next);
  final kind = deadlineWhen(days) == DeadlineWhen.soon
      ? PivaKeyKind.soon
      : PivaKeyKind.later;
  return (kind: kind, days: days, day: next);
}

// ── The budget against its pace ───────────────────────────────────────────

class BudgetPace {
  const BudgetPace({
    required this.spent,
    required this.limit,
    required this.evenSpend,
    required this.days,
  });

  final double spent;
  final double limit;

  /// What an even spend would have reached by today.
  final double evenSpend;

  /// Days in the month.
  final int days;

  /// Spent over limit, **not clamped**: 1.1 is 110%.
  double get pct => limit <= 0 ? 0 : spent / limit;

  /// What is left of the limit; negative once it is over.
  double get free => limit - spent;

  /// Whole euros spent beyond the even spend (zero or less: on or under it).
  int get aheadEuros => (spent - evenSpend).round();

  /// Over 100%, to the cent (a float sum of cents must not light the lamp).
  bool get over => limit > 0 && _cents(spent) > _cents(limit);

  /// The ruler's bar, 0..1 of its width: all that is spent, and the part of it
  /// that is within the even spend (the rest is "beyond the pace").
  double get spentFraction => pct.clamp(0, 1);
  double get inPaceFraction =>
      limit <= 0 ? 0 : (math.min(spent, evenSpend) / limit).clamp(0, 1);
}

/// [spent] of [limit] on [today]'s day of its month.
BudgetPace budgetPace(double spent, double limit, DateTime today) {
  final days = DateTime(today.year, today.month + 1, 0).day;
  return BudgetPace(
    spent: spent,
    limit: limit,
    evenSpend: limit * today.day / days,
    days: days,
  );
}

int _cents(double v) => (v * 100).round();

// ── Days ──────────────────────────────────────────────────────────────────

/// The local calendar day of [d], at midnight.
DateTime _dayOf(DateTime d) {
  final l = d.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// Whole calendar days from [from] to [to]; negative when [to] is earlier.
/// Through UTC midnights, so a clock change never makes a day 23 or 25 hours.
int daysBetween(DateTime from, DateTime to) {
  final a = _dayOf(from);
  final b = _dayOf(to);
  return DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}
