import 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/core/movimenti_rules.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:intl/intl.dart';

/// The rules of the Aggiungi screen, pure: what the keypad types, what the date
/// tile says and what the display says about a merchant the ledger knows.

const _maxWholeDigits = 7;
const _maxDecimals = 2;

/// The amount after a key of the calculator keypad. The text always uses a dot
/// ("54.20"), whatever the language: the screen swaps in its own separator to
/// show it. [key] is a digit, `'.'` or `'back'`; anything else changes nothing.
String pressAmountKey(String text, String key) {
  if (key == 'back') {
    return text.isEmpty ? '' : text.substring(0, text.length - 1);
  }
  if (key == '.') {
    if (text.contains('.')) return text;
    return text.isEmpty ? '0.' : '$text.';
  }
  if (key.length != 1 || !'0123456789'.contains(key)) return text;
  if (text == '0') return key;
  final point = text.indexOf('.');
  if (point == -1) {
    return text.length >= _maxWholeDigits ? text : '$text$key';
  }
  return text.length - point - 1 >= _maxDecimals ? text : '$text$key';
}

/// What the typed text is worth; an empty amount is nothing.
double amountOf(String text) => double.tryParse(text) ?? 0;

/// A number as the keypad holds it: a scanned receipt or a prefilled draft.
String amountEntryText(double value) => value.toStringAsFixed(2);

/// A date tile's value: "Oggi", "Ieri", else "9 dic" ("31 dic 2025" in another
/// year). [today] and [yesterday] are the words of the language.
String tileDate(
  DateTime day,
  DateTime now, {
  required String today,
  required String yesterday,
  required String locale,
}) => switch (dayKind(day, now)) {
  DayKind.today => today,
  DayKind.yesterday => yesterday,
  DayKind.other => DateFormat(
    day.year == now.year ? 'd MMM' : 'd MMM y',
    locale,
  ).format(day),
};

/// What an expense at [description] cost on average before, at the owner's own
/// share; null while there is nothing to average (under two times: a single
/// price is not an average) or nothing typed. [txns] is the raw ledger.
double? typicalSpend(String description, List<Transaction> txns) {
  final name = description.trim().toLowerCase();
  if (name.isEmpty) return null;
  final costs = [
    for (final t in txns)
      if (t.type == 'expense' &&
          t.amount < 0 &&
          t.description.trim().toLowerCase() == name)
        ownShare(t).abs(),
  ];
  if (costs.length < 2) return null;
  return costs.reduce((a, b) => a + b) / costs.length;
}
