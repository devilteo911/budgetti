import 'package:budgetti/core/finance_math.dart' show parseAmount;
import 'package:budgetti/core/home_rules.dart' show deadlineLit;
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';

/// The rules of the Partita IVA edit screens (*Una scadenza*, *Il profilo*,
/// *L'anno prima*). Pure: no Flutter, no I/O, `today` comes in. The fiscal rules
/// stay in the engine (`models/piva.dart`: `parseProfileForm`, `declaredFromForm`);
/// these are what the screens say and ask around them
/// (`test/piva_form_rules_test.dart`).

// ── Una scadenza ──────────────────────────────────────────────────────────

/// What the label on top of the display says the deadline is.
enum DeadlineOrigin { official, estimate, fresh }

/// A saved row is the accountant's ([DeadlineOrigin.official]), a calendar row
/// nobody confirmed is an estimate, and no row is a new deadline.
DeadlineOrigin deadlineOrigin(PivaDeadline? d) => d == null
    ? DeadlineOrigin.fresh
    : d.estimated
    ? DeadlineOrigin.estimate
    : DeadlineOrigin.official;

/// Whether the lamp of the display is lit: the Home's rule (`deadlineLit`) asked of
/// the row as the form holds it now — the typed [amount] (keypad text, a dot),
/// the chosen [due] day and [paid] state. A new deadline is the owner's own, so
/// official; an estimate stays an estimate until it is saved, so it never lights.
bool deadlineFormLit({
  required PivaDeadline? row,
  required String amount,
  required DateTime? due,
  required bool paid,
  required DateTime today,
}) {
  final value = double.tryParse(amount);
  if (value == null || due == null) return false;
  return deadlineLit(
    PivaDeadline(
      key: row?.key ?? '',
      kind: row?.kind ?? 'imposta',
      label: '',
      dueDate: due,
      amount: value,
      estimated: row?.estimated ?? false,
      paidDate: paid ? today : null,
      paymentId: row?.paymentId,
      note: '',
    ),
    today,
  );
}

/// The first rule a deadline form broke, in field order.
enum DeadlineIssue { amount, due, label }

/// Zero is an amount ("nothing due" is something the accountant says); a label
/// is asked only of a [labelRequired] (hand-made) deadline, and spaces are none.
DeadlineIssue? deadlineIssue({
  required String amount,
  required DateTime? due,
  required bool labelRequired,
  required String label,
}) {
  final value = double.tryParse(amount);
  if (value == null || !value.isFinite || value < 0) {
    return DeadlineIssue.amount;
  }
  if (due == null) return DeadlineIssue.due;
  if (labelRequired && label.trim().isEmpty) return DeadlineIssue.label;
  return null;
}

/// The server keeps `kind` as text: anything but `contributi` is `imposta`.
String storedKind(String kind) =>
    kind == 'contributi' ? 'contributi' : 'imposta';

// ── The keypad's figure ───────────────────────────────────────────────────

/// What the keypad typed ("1240.50", always a dot) reads on the display: the
/// whole part grouped, the decimals as typed, the language's separators. Nothing
/// typed is no figure (the display shows dashes, never a zero).
String? entryFigure(
  String typed, {
  required String group,
  required String decimal,
}) {
  if (typed.isEmpty) return null;
  final point = typed.indexOf('.');
  final whole = point < 0 ? typed : typed.substring(0, point);
  final tail = point < 0 ? '' : '$decimal${typed.substring(point + 1)}';
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(group);
    grouped.write(whole[i]);
  }
  return '$grouped$tail';
}

// ── Il profilo ────────────────────────────────────────────────────────────

/// What stands under "Aliquota al 5%": the last year of the 5% ("Fino al 2027"),
/// or the general words ("Ridotta per i primi cinque anni").
enum StartupLine { until, reduced }

/// The 5% runs the opening year and the four after it. Artigiani and commercianti
/// with the INPS 35% reduction say it in general words (the reduction is the
/// other half of the story), and so does a form with no year yet.
({StartupLine kind, int? year}) startupLine({
  required String startYear,
  required String fund,
  required bool reduction,
}) {
  final withReduction =
      reduction && (fund == 'artigiani' || fund == 'commercianti');
  final year = RegExp(r'^\d{4}$').hasMatch(startYear.trim())
      ? int.parse(startYear.trim())
      : null;
  if (withReduction || year == null) {
    return (kind: StartupLine.reduced, year: null);
  }
  // ponytail: the engine's `startupYears` (5) is private; a test pins this to
  // `taxRate`, so a table change fails there instead of lying on the screen.
  return (kind: StartupLine.until, year: year + 4);
}

/// Whether the coefficient in the tile is the code's own group: "ministeriale"
/// goes under it. A code with no group has nothing to be ministerial against.
bool isMinisterial(String atecoCode, String coefficient) {
  final group = coefficientFor(atecoCode);
  return group != null && parseAmount(coefficient) == group;
}

/// What the coefficient field does after the ATECO code changed to [code]: an
/// empty one, or one still holding the number the code put there ([prefilled]),
/// takes the new group (`fill`, which the screen writes in its own number format;
/// `prefilled` is then the group); one typed by hand stays (`fill` null). A code
/// with no group changes nothing.
({double? fill, double? prefilled}) coefficientAfterAteco({
  required String code,
  required String coefficient,
  required double? prefilled,
}) {
  final group = coefficientFor(code);
  final typed = coefficient.trim();
  if (group != null &&
      (typed.isEmpty ||
          (prefilled != null && parseAmount(typed) == prefilled))) {
    return (fill: group, prefilled: group);
  }
  return (fill: null, prefilled: prefilled);
}

// ── L'anno prima ──────────────────────────────────────────────────────────

/// What the entry of last year's income says about the ledger: where it starts
/// and what it says for the year ([DeclaredNote.start]), where it starts only
/// (no profile yet to read a figure with), or that it is empty.
enum DeclaredNote { start, startOnly, empty }

({DeclaredNote kind, DateTime? start, double? figure}) declaredNote({
  required DateTime? ledgerStart,
  required double? figure,
}) => ledgerStart == null
    ? (kind: DeclaredNote.empty, start: null, figure: null)
    : (
        kind: figure == null ? DeclaredNote.startOnly : DeclaredNote.start,
        start: ledgerStart,
        figure: figure,
      );

/// [p] as the input the write takes, with [declaredIncome] in place of its own:
/// every other field exactly as it is.
PivaProfileInput profileInputOf(
  PivaProfileData p,
  Map<String, double?> declaredIncome,
) => PivaProfileInput(
  atecoCode: p.atecoCode,
  coefficient: p.coefficient,
  startYear: p.startYear,
  startupRate: p.startupRate,
  fundType: p.fundType,
  fundName: p.fundName,
  subjectiveRate: p.subjectiveRate,
  integrativeRate: p.integrativeRate,
  minSubjective: p.minSubjective,
  minIntegrative: p.minIntegrative,
  inpsReduction: p.inpsReduction,
  incomeCategories: p.incomeCategories,
  declaredIncome: declaredIncome,
);

/// [p] as the ledger alone would read it for [year]: that year's declared answer
/// taken out, so [compensiForYear] gives what the ledger says (the sentence under
/// the *L'anno prima* figure), not what the owner declared.
PivaProfileData withoutDeclared(PivaProfileData p, int year) => PivaProfileData(
  atecoCode: p.atecoCode,
  coefficient: p.coefficient,
  startYear: p.startYear,
  startupRate: p.startupRate,
  fundType: p.fundType,
  fundName: p.fundName,
  subjectiveRate: p.subjectiveRate,
  integrativeRate: p.integrativeRate,
  minSubjective: p.minSubjective,
  minIntegrative: p.minIntegrative,
  inpsReduction: p.inpsReduction,
  incomeCategories: p.incomeCategories,
  declaredIncome: {...p.declaredIncome}..remove('$year'),
);

/// What the ledger alone says for [year] in the terms the *L'anno prima* field
/// asks for: the gross as it reached the bank, so for a cassa the compensi plus
/// the integrativo collected (for the other funds the two are the same).
double ledgerGross(PivaProfileData p, List<Transaction> txns, int year) {
  final ledgerOnly = withoutDeclared(p, year);
  return compensiForYear(ledgerOnly, txns, year) +
      integrativeCollected(txns, ledgerOnly, year);
}
