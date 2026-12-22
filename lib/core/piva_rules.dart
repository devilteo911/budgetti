import 'dart:math' as math;

import 'package:budgetti/core/home_rules.dart' show deadlineLit;
import 'package:budgetti/core/plan_rules.dart' show elidesArticle;
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';

/// The rules of the Partita IVA screens. Pure: no Flutter, no I/O, `today`
/// comes in. They sit on the engine (`models/piva.dart`: `deadlines`,
/// `deadlineState`, `PivaYear`) and never recompute a fiscal figure; the widgets
/// only draw what these return (`test/piva_rules_test.dart`). Which deadline
/// lights a lamp is `deadlineLit` in `home_rules.dart`.

/// The local day of [d] as a number that sorts like the calendar.
int _ord(DateTime d) {
  final l = d.toLocal();
  return l.year * 10000 + l.month * 100 + l.day;
}

/// Sums to the cent: a float sum of cents must not show 7342.980000000001.
double _sum(Iterable<double> xs) =>
    (xs.fold<double>(0, (a, b) => a + b) * 100).round() / 100;

// ── The next deadline ─────────────────────────────────────────────────────

/// The next deadline: of the unpaid ones still ahead (today counts), the one
/// whose day comes first; `null` if there is none. A row with no day is never
/// "next", nor is a past one (overdue or not recorded) or a paid one, nor one of
/// 0 € ("acconto non dovuto": it asks for nothing, as for the Home's key and the
/// reminders). Of two on the same day the first in [rows] wins.
PivaDeadline? nextPivaDeadline(List<PivaDeadline> rows, DateTime today) {
  PivaDeadline? next;
  for (final r in rows) {
    final due = r.dueDate;
    if (due == null ||
        owed(r) <= 0 ||
        deadlineState(r, today) != DeadlineState.due) {
      continue;
    }
    final best = next?.dueDate;
    if (best == null || _ord(due) < _ord(best)) next = r;
  }
  return next;
}

/// The ruler under the display: the days of the month the next deadline falls
/// in (this month when nothing is next), a mark on today where today is in that
/// month, a mark on the deadline's day. The end labels ("1 dic", "31") give way
/// to a mark that would stand on them.
typedef DayRuler = ({
  DateTime month,
  int days,
  int? today,
  int? due,
  bool dueLit,
  bool showFirst,
  bool showLast,
});

DayRuler dayRuler(PivaDeadline? next, DateTime today) {
  final due = next?.dueDate?.toLocal();
  final month = due == null
      ? DateTime(today.year, today.month)
      : DateTime(due.year, due.month);
  final days = DateTime(month.year, month.month + 1, 0).day;
  final here = today.year == month.year && today.month == month.month;
  final todayDay = here ? today.day : null;
  final marks = [todayDay, due?.day].whereType<int>();
  return (
    month: month,
    days: days,
    today: todayDay,
    due: due?.day,
    dueLit: next != null && deadlineLit(next, today),
    showFirst: marks.every((d) => d > 6),
    showLast: marks.every((d) => d < days - 1),
  );
}

// ── The three tiles ───────────────────────────────────────────────────────

/// *Entro dicembre*: what is unpaid and still ahead in [month] (the next
/// deadline's, else today's); *In ritardo*: the official amounts past their day;
/// *Non registrate*: the estimates past their day, which are not late (most
/// likely paid and never entered). A row with no day is in none of the month's.
typedef ScadenzeTiles = ({
  DateTime month,
  double monthSum,
  int monthCount,
  double overdue,
  int overdueCount,
  double unrecorded,
  int unrecordedCount,
});

ScadenzeTiles scadenzeTiles(List<PivaDeadline> rows, DateTime today) {
  final next = nextPivaDeadline(rows, today)?.dueDate?.toLocal();
  final month = next == null
      ? DateTime(today.year, today.month)
      : DateTime(next.year, next.month);
  final inMonth = [
    for (final r in rows)
      if (r.dueDate != null &&
          deadlineState(r, today) == DeadlineState.due &&
          r.dueDate!.toLocal().year == month.year &&
          r.dueDate!.toLocal().month == month.month)
        r,
  ];
  final totals = deadlineTotals(rows, today);
  return (
    month: month,
    monthSum: _sum(inMonth.map(owed)),
    monthCount: inMonth.length,
    overdue: totals.overdue,
    overdueCount: totals.count.overdue,
    unrecorded: totals.unrecorded,
    unrecordedCount: totals.count.unrecorded,
  );
}

// ── "Poi": what follows, by day ───────────────────────────────────────────

/// The rows of one day, summed. [official] only when every row is: a sum with
/// an estimate in it is an estimate. [lit] when the lamp rule lights any of them.
class DayGroup {
  const DayGroup({
    required this.day,
    required this.count,
    required this.sum,
    required this.official,
    required this.lit,
  });

  final DateTime day;
  final int count;
  final double sum;
  final bool official;
  final bool lit;
}

/// The unpaid deadlines ahead with a day, other than the next one (the display
/// shows that), grouped by day, a section per year.
List<({int year, List<DayGroup> days})> thenGroups(
  List<PivaDeadline> rows,
  DateTime today,
) {
  final next = nextPivaDeadline(rows, today);
  final byDay = <int, List<PivaDeadline>>{};
  for (final r in rows) {
    if (r.dueDate == null ||
        identical(r, next) ||
        deadlineState(r, today) != DeadlineState.due) {
      continue;
    }
    (byDay[_ord(r.dueDate!)] ??= []).add(r);
  }
  final out = <({int year, List<DayGroup> days})>[];
  for (final k in byDay.keys.toList()..sort()) {
    final rs = byDay[k]!;
    final d = rs.first.dueDate!.toLocal();
    final group = DayGroup(
      day: DateTime(d.year, d.month, d.day),
      count: rs.length,
      sum: _sum(rs.map(owed)),
      official: rs.every((r) => !r.estimated),
      lit: rs.any((r) => deadlineLit(r, today)),
    );
    if (out.isEmpty || out.last.year != d.year) {
      out.add((year: d.year, days: [group]));
    } else {
      out.last.days.add(group);
    }
  }
  return out;
}

// ── "Tutte le scadenze" ───────────────────────────────────────────────────

/// Latest day first, a missing day last.
int _latestFirst(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return _ord(b).compareTo(_ord(a));
}

/// The calendar by state: *Da versare* (due, overdue and going on in instalments, as the engine ordered
/// them), *Passate, non registrate*, *Pagate* (the latest payment first, then
/// the later due day, then the engine's order).
({
  List<PivaDeadline> toPay,
  List<PivaDeadline> unrecorded,
  List<PivaDeadline> paid,
})
deadlineSections(List<PivaDeadline> rows, DateTime today) {
  List<PivaDeadline> of(bool Function(DeadlineState s) keep) => [
    for (final r in rows)
      if (keep(deadlineState(r, today))) r,
  ];
  final order = {for (var i = 0; i < rows.length; i++) rows[i]: i};
  // `List.sort` is not stable: the engine's index breaks a tie.
  final paid = of((s) => s == DeadlineState.paid)
    ..sort((a, b) {
      final byPaid = _latestFirst(a.paidDate, b.paidDate);
      if (byPaid != 0) return byPaid;
      final byDue = _latestFirst(a.dueDate, b.dueDate);
      return byDue != 0 ? byDue : order[a]!.compareTo(order[b]!);
    });
  return (
    toPay: of(
      (s) =>
          s == DeadlineState.due ||
          s == DeadlineState.overdue ||
          s == DeadlineState.partial,
    ),
    unrecorded: of((s) => s == DeadlineState.unrecorded),
    paid: paid,
  );
}

/// The mark in front of a row: a lit dot (an official one the lamp rule lights),
/// a filled one (official), a hollow one (estimate), a dashed one (past, never
/// recorded: neutral), a check (paid).
enum DeadlineSign { lit, official, estimate, unrecorded, paid }

DeadlineSign deadlineSign(PivaDeadline d, DateTime today) {
  final state = deadlineState(d, today);
  if (state == DeadlineState.paid) return DeadlineSign.paid;
  if (state == DeadlineState.unrecorded) return DeadlineSign.unrecorded;
  if (deadlineLit(d, today)) return DeadlineSign.lit;
  return d.estimated ? DeadlineSign.estimate : DeadlineSign.official;
}

/// Whether a row has the check key that marks it paid: every unpaid one but an
/// estimate not yet due (nothing to mark: it opens its screen like any row, whose
/// "Pagata" tile can still say it was paid ahead).
bool showsMarkPaid(PivaDeadline d, DateTime today) {
  final state = deadlineState(d, today);
  return state != DeadlineState.paid &&
      !(d.estimated && state == DeadlineState.due);
}

/// Whether the year goes after a day ("30 giugno 2027"): a day of another year
/// always, and the day of a row [past] its time (the unrecorded ones: the board
/// writes "30 novembre 2026" there and "16 dicembre" on a row still to pay).
bool dayShowsYear(DateTime day, DateTime today, {bool past = false}) =>
    past || day.toLocal().year != today.year;

/// The rows of the calendar behind [d]: those of a commitment, else itself.
List<PivaDeadline> itemsOf(PivaDeadline d) =>
    d is PivaCommitment ? d.items : [d];

/// Whether the linked expenses alone cover [d] (nothing marked by hand).
bool coveredByLinks(PivaDeadline d) =>
    d.parts.isNotEmpty &&
    d.amount - d.parts.fold<double>(0, (a, p) => a + p.amount) < 0.005;

/// [d] as the row a save writes: what the accountant or the owner changed over
/// what it already says. A row its linked expenses cover holds no paid day of
/// its own (it would stay paid after an unlink).
PivaPaymentData savedRow(
  PivaDeadline d, {
  double? amount,
  DateTime? dueDate,
  required DateTime? paidDate,
  String? note,
}) => PivaPaymentData(
  id: d.paymentId ?? '',
  key: d.key,
  kind: d.kind,
  label: d.label,
  dueDate: dueDate ?? d.dueDate,
  amount: amount ?? d.amount,
  paidDate: paidDate,
  note: note ?? d.note,
);

final _taxWords = RegExp(
  r'\b(f24|inps|inarcassa|agenzia|entrate|pagopa|tass[ae]|tax(es)?|impost[ae]|contribut[io])\b',
  caseSensitive: false,
);

/// The expenses to offer as a payment of [c], tied to no commitment yet: those
/// that read like a tax first, then the nearest to its day.
/// ponytail: 60 of the others at most; an older one is linked from its own page.
List<Transaction> paymentCandidates(List<Transaction> txns, PivaDeadline c) {
  final due = c.dueDate ?? DateTime.now();
  final free =
      [
        for (final t in txns)
          if (t.isExpense && (t.taxCommitmentId ?? '').isEmpty) t,
      ]..sort((a, b) {
        final x = a.date
            .difference(due)
            .abs()
            .compareTo(b.date.difference(due).abs());
        return x != 0 ? x : a.id.compareTo(b.id);
      });
  bool tax(Transaction t) =>
      _taxWords.hasMatch('${t.description} ${t.category}');
  return [...free.where(tax), ...free.where((t) => !tax(t)).take(60)];
}

/// Whether a deadline can go "back to the estimate": it has a saved row and, with
/// its rows gone, the calendar still has an estimate under the same `key`. The
/// calendar is recomputed without the row, because an official amount of
/// contributions also moves the estimated tax rows: looking at the current list
/// is not enough. A hand-made row (empty `key`) or one whose `key` the calendar
/// no longer generates has nothing to go back to — it can only be deleted.
bool canRevertToEstimate(
  PivaProfileData profile,
  List<Transaction> txns,
  List<PivaPaymentData> payments,
  PivaDeadline d,
  DateTime now,
) {
  final items = itemsOf(d).where((r) => r.key.isNotEmpty);
  final ids = {for (final r in items) ?r.paymentId};
  if (ids.isEmpty) return false;
  final keys = {for (final r in items) r.key};
  final without = [
    for (final p in payments)
      if (!ids.contains(p.id)) p,
  ];
  return deadlines(
    profile,
    txns,
    without,
    now,
  ).any((r) => keys.contains(r.key) && r.estimated);
}

// ── Compensi ──────────────────────────────────────────────────────────────

/// What the sentence under the compensi says of the year before.
enum PctKind { up, down, flat, fresh, none, priorDeclared }

/// The sentence under the figure: [PctKind.up] / `down` beyond half a point
/// ("Il 22% in più del 2025"), `flat` within it, `fresh` when the year before
/// was a real zero, `priorDeclared` when it is one declared figure and this year
/// is running (no stretch to compare), `none` when the ledger does not reach it.
/// [sameDate] is "alla stessa data": a running year is set against the same
/// stretch of the one before. [percent] is the whole number said.
({PctKind kind, int percent, bool sameDate}) pctLine({
  required double? pct,
  required bool running,
  required bool noStretch,
  required bool noPrev,
}) {
  final p = pct;
  final kind = noStretch
      ? PctKind.priorDeclared
      : noPrev
      ? PctKind.none
      : p == null
      ? PctKind.fresh
      : p > 0.5
      ? PctKind.up
      : p < -0.5
      ? PctKind.down
      : PctKind.flat;
  return (
    kind: kind,
    percent: p == null ? 0 : p.abs().round(),
    sameDate: running,
  );
}

/// Whether the Italian article before a percentage drops its vowel: "L'8%",
/// "L'11%", "L'1%", "L'81%", but "Il 22%" (the same sound as `elidesArticle`'s
/// days, and every "ottanta…").
bool percentElides(int p) => elidesArticle(p) || p == 1 || (p >= 80 && p <= 89);

/// The limit of the regime for the year, from the engine's table: the bar
/// ([fill], 0..1 of [limit]) and what is [remaining] in whole euros (rounded up:
/// "0 left" is only said on the limit; once [over] it is the excess).
typedef LimitReading = ({
  double limit,
  double exit,
  double fill,
  int remaining,
  bool over,
});

LimitReading limitReading(double compensi, int year) {
  final l = forfettarioLimits(year);
  final cents = (compensi * 100).round();
  final limitCents = (l.limit * 100).round();
  final over = cents > limitCents;
  final gap = (over ? cents - limitCents : limitCents - cents);
  return (
    limit: l.limit,
    exit: l.exit,
    fill: (compensi / l.limit).clamp(0.0, 1.0),
    remaining: (gap + 99) ~/ 100,
    over: over,
  );
}

/// The years of the ruler, oldest first: from the opening year to the current
/// one, five at most. A longer stretch walks with the chosen year, which keeps
/// two from the right edge (Statistiche's ruler), never before the opening year.
List<int> pivaYears(int selected, int startYear, DateTime now) {
  final start = math.min(startYear, now.year);
  final last = math.min(now.year, selected + 2);
  final first = math.max(start, last - 4);
  return [for (var y = first; y <= math.min(now.year, first + 4); y++) y];
}

/// [year] moved by [delta], inside the opening year and the current one.
int stepPivaYear(int year, int delta, int startYear, DateTime now) =>
    (year + delta).clamp(math.min(startYear, now.year), now.year);

// ── Receipts ──────────────────────────────────────────────────────────────

/// What a line of a receipt is; the screen names it.
enum ReceiptKind {
  bank,
  integrativo,
  compensi,
  gross,
  contributions,
  taxable,
  tax,
}

/// A line of a receipt: the [sign] of the operation (blank, ×, −, =), what it
/// is, its [amount], the [percent] a × line applies, a [bold] total and the
/// heavier [rule] above it.
class ReceiptRow {
  const ReceiptRow(
    this.sign,
    this.kind,
    this.amount, {
    this.percent,
    this.bold = false,
    this.rule = false,
  });

  final String sign;
  final ReceiptKind kind;
  final double amount;
  final double? percent;
  final bool bold;
  final bool rule;
}

/// A cassa with an integrativo: what the bank credited, less what is to remit
/// (not income), is the compensi.
List<ReceiptRow> integrativoReceipt({
  required double bank,
  required double toRemit,
  required double compensi,
}) => [
  ReceiptRow('', ReceiptKind.bank, bank),
  ReceiptRow('−', ReceiptKind.integrativo, toRemit),
  ReceiptRow('=', ReceiptKind.compensi, compensi, bold: true, rule: true),
];

/// The tax, step by step: the engine's [PivaYear] as lines. Nothing is
/// computed here.
List<ReceiptRow> taxReceipt(
  PivaYear e, {
  required double coefficient,
  required double ratePct,
}) => [
  ReceiptRow('', ReceiptKind.compensi, e.revenue),
  ReceiptRow('×', ReceiptKind.gross, e.grossIncome, percent: coefficient),
  ReceiptRow('−', ReceiptKind.contributions, e.contributionsPaid),
  ReceiptRow('=', ReceiptKind.taxable, e.taxable, bold: true, rule: true),
  ReceiptRow('×', ReceiptKind.tax, e.tax, percent: ratePct),
];

// ── Where the euro goes ───────────────────────────────────────────────────

/// The estimate as three parts of the compensi: what stays with the owner, the
/// contributions, the tax. The shares are fractions of the compensi (of what is
/// owed when that is more: the bar never shows a negative part). [keptPercent]
/// is "L'81% dei compensi resta a te", null without compensi.
typedef NetStack = ({
  double net,
  double contributions,
  double tax,
  double netShare,
  double contributionsShare,
  double taxShare,
  int? keptPercent,
});

NetStack? netStack(PivaYear e) {
  final total = math.max(e.revenue, e.tax + e.contributions);
  if (total <= 0) return null;
  return (
    net: e.net,
    contributions: e.contributions,
    tax: e.tax,
    netShare: math.max(0.0, e.net) / total,
    contributionsShare: e.contributions / total,
    taxShare: e.tax / total,
    keptPercent: e.revenue > 0
        ? math.max(0, (e.net / e.revenue * 100).round())
        : null,
  );
}

/// A title of three words or more broken in two lines at the space nearest its
/// middle, as the board sets "Il registro non / copre tutto il 2025": a plain
/// wrap would fill the first line and leave "2025" alone. The words are the
/// ARB's (the web's), the break is a matter of layout, so it is made here.
String balancedBreak(String title) {
  final spaces = [
    for (var i = 0; i < title.length; i++)
      if (title[i] == ' ') i,
  ];
  if (spaces.length < 2) return title;
  final middle = title.length / 2;
  var best = spaces.first;
  for (final i in spaces) {
    if ((i - middle).abs() < (best - middle).abs()) best = i;
  }
  return '${title.substring(0, best)}\n${title.substring(best + 1)}';
}
