import 'package:budgetti/core/add_rules.dart' show splitMax;
import 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/models/transaction.dart';

/// What the transaction's detail screen works out before it draws, pure.

int _cents(double v) => (v * 100).round();

/// The three parts of a shared [expense] (the bar of the board): what is the
/// owner's, what already came back and what is still missing — they add up to
/// the amount — and the [surplus] when more came back than was owed, which the
/// screen says in a neutral note and never draws as a part.
({double own, double received, double missing, double surplus}) shareParts(
  Transaction expense,
  Receivable r,
) {
  double euros(int cents) => (cents < 0 ? 0 : cents) / 100;
  final owed = _cents(r.owed);
  return (
    own: euros(_cents(expense.amount.abs()) - owed),
    received: euros(_cents(r.received).clamp(0, owed < 0 ? 0 : owed)),
    missing: euros(_cents(r.outstanding)),
    surplus: euros(-_cents(r.outstanding)),
  );
}

/// The incomes the "Collega un rimborso" sheet offers: free ones (positive, not
/// a transfer, no `reimbursesId`), the most recent first. [preselected] is the
/// first whose amount is exactly [outstanding] to the cent, else null: the owner
/// picks, we never guess an amount that is not right.
///
/// ponytail: only the rows of [txns] (the app's 12-month ledger) are offered;
/// an income older than that is linked from its own page.
({List<Transaction> rows, String? preselected}) reimbursementCandidates(
  List<Transaction> txns, {
  required double outstanding,
}) {
  final rows = [
    for (final t in txns)
      if (t.isIncome && (t.reimbursesId ?? '').isEmpty) t,
  ]..sort((a, b) => b.date.compareTo(a.date));
  final want = _cents(outstanding);
  final match = rows.where((t) => _cents(t.amount) == want).firstOrNull;
  return (rows: rows, preselected: match?.id);
}

/// One tick of a plan: paid and tied to a movement, paid by the calendar with no
/// movement (hollow), or still to come.
enum RataTick { linked, unlinked, future }

/// A plan of [count] rates as ticks: the [linked] ones first (never more than
/// there are rates), then the ones the calendar says are [paid] with no movement
/// behind them, then the rest.
List<RataTick> rataTicks({
  required int count,
  required int paid,
  required int linked,
}) {
  if (count <= 0) return const [];
  final l = linked.clamp(0, count);
  final u = (paid.clamp(0, count) - l).clamp(0, count - l);
  return [
    for (var i = 0; i < count; i++)
      i < l
          ? RataTick.linked
          : i < l + u
          ? RataTick.unlinked
          : RataTick.future,
  ];
}

/// The knob's best guess of how [othersShare] of [amount] was split (the split
/// is never stored): the whole amount is "all advanced", nothing is one person,
/// else the smallest table (2–8 people) and fewest offered shares whose
/// [splitShare] gives exactly that share. A share typed by hand matches no
/// split: null.
///
/// ponytail: several splits can give one share (half is 2 people or 4 with one
/// offered); the smallest is the guess, and the owner turns the knob anyway.
({int people, int offered, bool all})? inferSplit(
  double amount,
  double othersShare,
) {
  final total = amount.abs();
  if (_cents(othersShare) <= 0) return (people: 1, offered: 0, all: false);
  if (_cents(othersShare) == _cents(total)) {
    return (people: 1, offered: 0, all: true);
  }
  for (var n = 2; n <= splitMax; n++) {
    for (var k = 0; k <= n - 2; k++) {
      if (_cents(splitShare(total, n, offered: k)) == _cents(othersShare)) {
        return (people: n, offered: k, all: false);
      }
    }
  }
  return null;
}

/// What "give up the rest" does to [expense]: the owner's part now, the owner's
/// part after (the others' share drops to what already came back, [writeOffShare])
/// and the sum given up. [rows] is the raw, unwindowed list.
({double yours, double becomes, double givenUp}) giveUpPreview(
  Transaction expense,
  List<Transaction> rows,
) {
  final total = expense.amount.abs();
  final after = writeOffShare(expense, rows);
  return (
    yours: _own(total, expense.othersShare),
    becomes: _own(total, after),
    givenUp: receivable(expense, rows).outstanding,
  );
}

double _own(double total, double othersShare) {
  final cents = _cents(total) - _cents(othersShare);
  return (cents < 0 ? 0 : cents) / 100;
}
