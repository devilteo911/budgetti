/// What the Movimenti list says about itself, as pure functions: the day groups
/// and their headers. Nothing here reads the clock, a database or a widget.
library;

import 'package:budgetti/models/transaction.dart';

/// The rows of one calendar [day] and what the day came to.
class DayGroup {
  const DayGroup(this.day, this.net, this.rows);

  /// Midnight of the day.
  final DateTime day;

  /// What the day's rows add up to, as they read (the board's "Ieri −189,00"
  /// over a −60 and a −129 dinner whose owner's part is 86): transfers left
  /// out, neither income nor expense. The own share is the period figure's
  /// rule, not the day's header, which must equal the rows under it.
  final double net;
  final List<Transaction> rows;
}

/// [txns] (newest first, as the page query gives them) grouped by day.
List<DayGroup> dayGroups(List<Transaction> txns) =>
    _groups(txns, (d) => DateTime(d.year, d.month, d.day));

/// The same rows grouped by month (the group's [DayGroup.day] is the 1st), for
/// a list that spans more than a month or answers a search: a header that said
/// only "Venerdì 11" would not say which.
List<DayGroup> monthGroups(List<Transaction> txns) =>
    _groups(txns, (d) => DateTime(d.year, d.month));

List<DayGroup> _groups(
  List<Transaction> txns,
  DateTime Function(DateTime) key,
) {
  final by = <DateTime, List<Transaction>>{};
  for (final t in txns) {
    by.putIfAbsent(key(t.date), () => []).add(t);
  }
  final days = by.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final day in days) DayGroup(day, _net(by[day]!), by[day]!)];
}

double _net(List<Transaction> rows) {
  var sum = 0.0;
  for (final t in rows) {
    if (t.type != 'transfer') sum += t.amount;
  }
  final cents = (sum * 100).round() / 100;
  return cents == 0 ? 0.0 : cents; // never -0.0, it would format "-0,00"
}

enum DayKind { today, yesterday, other }

/// How a day header names [day]: "Oggi", "Ieri", or by its date.
DayKind dayKind(DateTime day, DateTime now) {
  final d = DateTime(day.year, day.month, day.day);
  final today = DateTime(now.year, now.month, now.day);
  if (d == today) return DayKind.today;
  if (d == DateTime(today.year, today.month, today.day - 1)) {
    return DayKind.yesterday;
  }
  return DayKind.other;
}

/// What the delete confirmation says about the [rows] it is about to delete:
/// the names of the first [max], how many more there are, and what they add up
/// to as the rows read (to the cent, never -0.0). A row without a description
/// is named by its category.
({List<String> shown, int more, double total}) deleteSummary(
  List<Transaction> rows,
) {
  const max = 3;
  String name(Transaction t) =>
      t.description.trim().isEmpty ? t.category : t.description.trim();
  final cents = (rows.fold(0.0, (s, t) => s + t.amount) * 100).round() / 100;
  return (
    shown: [for (final t in rows.take(max)) name(t)],
    more: rows.length > max ? rows.length - max : 0,
    total: cents == 0 ? 0.0 : cents,
  );
}
