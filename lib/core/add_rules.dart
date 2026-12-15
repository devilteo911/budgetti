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

/// The knob of "in quanti" has eight notches on three quarters of a turn.
const splitMax = 8;
const _knobStart = -135.0; // the first notch, lower left
const _knobStep = 270.0 / (splitMax - 1); // the last, lower right: +135

/// Where notch [people] (1–8) stands, in degrees clockwise from the top.
double splitAngle(int people) =>
    _knobStart + (people.clamp(1, splitMax) - 1) * _knobStep;

/// The notch a finger at [degrees] (clockwise from the top, −180…180) is on: the
/// nearest one, and the quarter turn at the bottom goes to the nearer end.
int splitCountAt(double degrees) {
  if (degrees <= _knobStart) return 1;
  if (degrees >= -_knobStart) return splitMax;
  return ((degrees - _knobStart) / _knobStep).round() + 1;
}

/// How many of the others the owner pays for without asking back stays below the
/// whole table: 0…[people] − 1.
int clampOffered(int offered, int people) =>
    offered.clamp(0, people > 1 ? people - 1 : 0);

/// What the others owe for an expense shared as the knob says, through the
/// editor's own rules: "in [people], of which I offer [offered]" is
/// `splitShare`, [all] ("Ho anticipato tutto") is the clamped whole amount.
double othersShareOf(
  double amount,
  int people, {
  int offered = 0,
  bool all = false,
}) => all
    ? clampShare(amount.abs(), amount)
    : splitShare(amount, people, offered: offered);

/// The date wheel turns a day every [wheelDegreesPerDay] of the finger's travel
/// round it, and a week at a time once the finger passes [wheelFastDegreesPerSecond].
const wheelDegreesPerDay = 6.0;
const wheelFastDegreesPerSecond = 360.0;

/// The days one step of the wheel moves, whichever way it turns.
int wheelDays(double degreesPerSecond) =>
    degreesPerSecond.abs() >= wheelFastDegreesPerSecond ? 7 : 1;

/// [day] moved by [days] calendar days (the time of day is kept) and held between
/// [first] and [last]: the wheel never passes today, which it reaches as [last]
/// says, and a [day] already on the last (or the first) day stays exactly as it is.
DateTime shiftDay(DateTime day, int days, DateTime first, DateTime last) {
  DateTime ymd(DateTime d) => DateTime(d.year, d.month, d.day);
  final moved = DateTime(
    day.year,
    day.month,
    day.day + days,
    day.hour,
    day.minute,
  );
  if (moved.isAfter(last)) return ymd(day) == ymd(last) ? day : last;
  if (ymd(moved).isBefore(ymd(first))) {
    return ymd(day) == ymd(first) ? day : first;
  }
  return moved;
}
