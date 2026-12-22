/// Partita IVA forfettaria: tax, contributions and deadlines, derived from a
/// profile, the ledger and the amounts the accountant saved.
///
/// This is the mirror of `web/src/piva.ts` minus the simulations
/// (`netFromRevenue`, `rateSwitch`, `thresholdStatus`, `grossMonthlyIncassi`,
/// `setAside`) and minus `writeFailure`. `parseProfileForm` is here too, with a
/// code (`ProfileFormError`) where the web has an English message. Same names,
/// same cases, same figures to the cent: the arithmetic follows the web's order
/// of operations on purpose, since JavaScript and Dart share IEEE-754 doubles
/// but not their rounding helpers.
///
/// "Ricavi" always means *compensi*: cash received, minus the integrativo a
/// `cassa` profile charges its clients (not income).
///
/// What the engine reads is the ledger, plus one figure the profile can hold: the
/// gross the owner declared for a past year the ledger does not cover
/// (`declaredIncome`). The public functions around it — `declaredFor`,
/// `compensiForYear`, the declared-aware `integrativeCollected`, `askDeclaredIncome`
/// and `ledgerCovers` — are part of the mirror, and so is `declaredFromForm`, the
/// rule of the previous-year field of the profile form: `parseProfileForm` only
/// passes the map through, the sheet runs the field's rule on it first.
///
/// The code is pure — no I/O, no database — and the clock is never read:
/// `now` / `today` are always injected by the caller. Days are local
/// `DateTime`s of which only year, month and day count.
///
/// Every fiscal figure lives in the year-keyed table below and nowhere else.
///
/// Change one, change both: `test/piva_test.dart` and `web/src/piva.test.ts`
/// run the same cases against the two engines.
library;

import 'dart:math';

import 'package:budgetti/core/finance_math.dart' show parseAmount;
import 'package:budgetti/models/transaction.dart';

// ── The fiscal table ──────────────────────────────────────────────────────
// Every fiscal figure of the module lives here and nowhere else, each with the
// source it was read from (verified 06/10/2026). Code below reads figures from
// `_rulesFor`, never as a literal.

/// The rules of one year. The fields with an initializer are the same in 2025
/// and 2026 (the web's BASE); the three required ones change every year.
class _Rules {
  const _Rules({required this.gsMax, required this.minimale, required this.band});

  // L. 190/2014 art. 1 c. 54 (85.000: stay in the regime the year after) and
  // c. 71 (100.000 received in the year: the regime ends that same year), as
  // amended by L. 197/2022 art. 1 c. 54; Circolare AdE 32/E del 5/12/2023, premessa:
  // https://www.agenziaentrate.gov.it/portale/documents/20143/5718712/Circolare_n_32_Regime+forfetario_05_12_2023.pdf/23d1370d-6bba-0eb7-70b8-d1d24d5a1c0f
  final double limit = 85000, exit = 100000;
  // Imposta sostitutiva: 15%, 5% for the first five years under the legal
  // conditions. Scheda AdE «Regime forfetario – Che cos'è»:
  // https://www.agenziaentrate.gov.it/portale/regime-forfetario-le-regole-2020-/infogen-regime-forfetario-le-regole-2020-
  final double taxRate = 15, startupTaxRate = 5;
  final int startupYears = 5;
  // Acconti of the imposta sostitutiva — fonte secondaria (fisco7.it, the norm
  // cited, official text not read): no acconto under 51,65 €; if the first rate
  // is ≤ 103 € everything is paid at once by 30/11 (art. 17 c. 3 D.P.R.
  // 435/2001); two equal rates for ISA activities (art. 58 D.L. 124/2019;
  // Risoluzione AdE 93/E del 12/11/2019:
  // https://www.agenziaentrate.gov.it/portale/documents/20143/2139920/Risoluzione+n.+93+del+12+novembre+2019.pdf/731cf395-788b-06d4-4d6b-f8f69be11928 ;
  // summary: https://www.fisco7.it/2025/11/forfettari-e-acconto-di-novembre-breve-guida/ )
  final double accontoMin = 51.65, accontoFirstMin = 103;
  // Gestione Separata (professionisti senza altra cassa): 26,07% = 25,00 IVS +
  // 0,72 + 0,35 ISCRO, same in 2025 and 2026 — Circolare INPS n. 8 del
  // 3/02/2026 par. 2 (2025: Circ. INPS n. 27 del 30/01/2025):
  // https://www.inps.it/content/dam/inps-site/it/scorporati/circolari-e-messaggi/2026/02/Circolare_15153/Allegati/16573_Circolare-numero-8-del-03-02-2026.pdf
  // Acconti at 80% of the contribution due for the year before (40% + 40%) —
  // fonte secondaria.
  final double gsRate = 26.07, gsAccontoPct = 80;
  // Artigiani 24%, commercianti 24,48% up to the `band` income, one point more
  // above it; maternità 0,62 €/mese = 7,44 €/anno. Circolare INPS n. 14 del
  // 9/02/2026 par. 1–5 (2025: Circ. INPS n. 38 del 7/02/2025, same rates):
  // https://www.inps.it/content/dam/inps-site/it/scorporati/circolari-e-messaggi/2026/02/Circolare_15162/Allegati/16561_Circolare-numero-14-del-09-02-2026.pdf
  final double artRate = 24, comRate = 24.48, overBandPoints = 1, maternity = 7.44;
  // Regime agevolato dei forfettari: -35% on the IVS contribution, on request,
  // both on the minimale and on what exceeds it; maternità stays due in full.
  // Circolare INPS n. 14/2026 par. 8–9; Circolare INPS n. 35 del 19/02/2016.
  final double reductionPct = 35;

  // gsMax: massimale GS (Circ. INPS 27/2025 for 2025, Circ. INPS 8/2026 for
  // 2026); minimale: artigiani/commercianti minimal income (Circ. INPS 38/2025,
  // 14/2026); band: income where the extra point starts (same circolari).
  // The GS minimale (18.808 € in 2026) is NOT a minimum due, so it is not here.
  final double gsMax, minimale, band;
}

const _rules = {
  2025: _Rules(gsMax: 120607, minimale: 18555, band: 55448),
  2026: _Rules(gsMax: 122295, minimale: 18808, band: 56224),
};

/// The rules of [year]: the newest known year ≤ [year], else the oldest known
/// (2024 → 2025 rules, 2027 → 2026 rules).
_Rules _rulesFor(int year) => _nearest(_rules, year);

/// The row of [year] in a year-keyed table: the newest known year ≤ [year], else the oldest.
T _nearest<T>(Map<int, T> table, int year) {
  final years = table.keys.toList()..sort();
  return table[years.lastWhere((y) => y <= year, orElse: () => years.first)] as T;
}

/// Inarcassa, by year. Rates, cap, minimi and dates: inarcassa.it «Contributi per gli
/// iscritti» and «Chi versa e quando»; the under-35 reduction: Regolamento Generale
/// Previdenza art. 4.4 and 5.4 (read 21/12/2026). The notes are those of the web's
/// `INARCASSA`:
///  - [cap]: the 14,5% is due up to this income (145.550 is the figure for income 2025;
///    the one for 2026 was not published).
///  - [minSubjective] 2025: 14,5% of 18.966, the limit the official 2025 guide gives.
///  - [maternity]: the two instalments, June and September. 2025: 72 € in all — fonte
///    secondaria; 2026: provisional.
///  - [avgIncome]: above it the reduced *rate* is lost on the WHOLE income, not on the
///    excess. 46.306 is the figure for 2025; the one for 2026 was not published.
class _Inarcassa {
  const _Inarcassa({required this.minSubjective, required this.minIntegrative, required this.maternity});

  static const double integrative = 4;
  static const int reducedYears = 5;
  final double rate = 14.5, reducedRate = 7.25, reducedMinDivisor = 3, cap = 145550, avgIncome = 46306;
  final double minSubjective, minIntegrative;
  final (double, double) maternity;
}

const _inarcassa = {
  2025: _Inarcassa(minSubjective: 2750, minIntegrative: 835, maternity: (36, 36)),
  2026: _Inarcassa(minSubjective: 2785, minIntegrative: 850, maternity: (45.5, 20)),
};

/// Whether the figures of [year] are those of the last year Inarcassa published.
bool inarcassaAssumed(int year) => !_inarcassa.containsKey(year);

/// Whether the under-35 reduction runs in [year]: five calendar years from the enrolment.
/// ponytail: turning 35 inside the five years ends it earlier; the owner unticks it then.
bool inarcassaReduced(PivaProfileData profile, int year) =>
    profile.under35 &&
    profile.fundYear > 0 &&
    year >= profile.fundYear &&
    year < profile.fundYear + _Inarcassa.reducedYears;

/// What Inarcassa asks for [year] on [revenue] (compensi). The minimi are a third while the
/// reduction runs; the rate is halved only if the income also stays within `avgIncome`.
/// ponytail: the year of enrolment counts whole (the minimi are due by month).
({double rate, double minSubjective, double minIntegrative, (double, double) maternity, double subjective, double integrative})
_inarcassaOf(PivaProfileData profile, double revenue, int year) {
  final r = _nearest(_inarcassa, year);
  final reduced = inarcassaReduced(profile, year);
  double minimum(double x) => _round2(reduced ? x / r.reducedMinDivisor : x);
  final gross = (revenue * profile.coefficient) / 100;
  final rate = reduced && gross <= r.avgIncome ? r.reducedRate : r.rate;
  final minSubjective = minimum(r.minSubjective), minIntegrative = minimum(r.minIntegrative);
  return (
    rate: rate,
    minSubjective: minSubjective,
    minIntegrative: minIntegrative,
    maternity: r.maternity,
    subjective: max(minSubjective, (min(gross, r.cap) * rate) / 100),
    integrative: max(minIntegrative, (revenue * _Inarcassa.integrative) / 100),
  );
}

/// The rate of soggettivo Inarcassa applies to [revenue] in [year], in percent.
double inarcassaRate(PivaProfileData profile, double revenue, int year) => _inarcassaOf(profile, revenue, year).rate;

/// The % of integrativo the fund charges the client on top of the fee, 0 when it has none.
/// The three INPS funds never have one, even if `integrativeRate` is left set.
double integrativePct(PivaProfileData p) => p.fundType == 'inarcassa'
    ? _Inarcassa.integrative
    : p.fundType == 'cassa' && p.integrativeRate > 0
    ? p.integrativeRate
    : 0.0;

/// Revenue limits of the regime for [year].
({double limit, double exit}) forfettarioLimits(int year) {
  final r = _rulesFor(year);
  return (limit: r.limit, exit: r.exit);
}

/// Imposta sostitutiva rate of [year] as a fraction: the startup rate for the
/// first `startupYears` years from `startYear`, the ordinary one after.
double taxRate(PivaProfileData profile, int year) {
  final r = _rulesFor(year);
  final startup = profile.startupRate && year < profile.startYear + r.startupYears;
  return (startup ? r.startupTaxRate : r.taxRate) / 100;
}

// ── Coefficiente di redditività ───────────────────────────────────────────
// Allegato 4, L. 190/2014 (art. 1 c. 54) — Agenzia delle Entrate, «Tabella
// Ateco con soglie di ricavi e percentuale di redditività»:
// https://www.agenziaentrate.gov.it/portale/documents/20143/241180/nuovo+regime+forfetario+TabellaAteco_Nuovo+regime+forfetario_Tabella+Ateco+con+soglie+di+ricavi+e+percentuale+di+redditivit%C3%A0.pdf/0b238223-88cc-6514-45a3-6438744b2d71
// Codici ATECO 2007, D.Lgs. 81/2025: until new coefficients are approved the
// income is set with the coefficient of the code "secondo la classificazione
// ATECO 2007" (D.Lgs. 12 giugno 2025 n. 81, G.U. n. 134 del 12/06/2025:
// https://www.gazzettaufficiale.it/atto/vediMenuHTML?atto.dataPubblicazioneGazzetta=2025-06-12&atto.codiceRedazionale=25G00090&tipoSerie=serie_generale&tipoVigenza=originario ).
// Not approved yet on 06/10/2026. A code written in ATECO 2025 can land in the
// wrong group where 2025 moved a division (47.x reordered, car repair 45.2 →
// 95.3): this is only a suggestion, the profile's `coefficient` is what counts.

/// (first code prefix, last code prefix, %) — a code matches when its digits
/// start with a prefix in that range (same length, compared as strings).
/// Written as data so that what the table leaves out is `null`: '46' and '47'
/// alone, '478' without its fourth digit, '34', '04', '76'…
const _coefficients = [
  ('10', '11', 40.0), // industrie alimentari e delle bevande
  ('45', '45', 40.0), // commercio all'ingrosso e al dettaglio: 45,
  ('462', '469', 40.0), //   46.2–46.9,
  ('471', '477', 40.0), //   47.1–47.7,
  ('479', '479', 40.0), //   47.9
  ('4781', '4781', 40.0), // commercio ambulante di alimentari e bevande
  ('55', '56', 40.0), // servizi di alloggio e ristorazione
  ('4782', '4789', 54.0), // commercio ambulante di altri prodotti (47.82, 47.89)
  ('461', '461', 62.0), // intermediari del commercio
  ('41', '43', 86.0), // costruzioni
  ('68', '68', 86.0), // attività immobiliari
  ('64', '66', 78.0), // servizi finanziari e assicurativi
  ('69', '75', 78.0), // attività professionali, scientifiche, tecniche
  ('85', '88', 78.0), // istruzione, sanità, assistenza sociale
  // altre attività economiche — note 62 (software) is here, not at 78:
  ('01', '03', 67.0), ('05', '09', 67.0), ('12', '33', 67.0), ('35', '39', 67.0),
  ('49', '53', 67.0), ('58', '63', 67.0), ('77', '82', 67.0), ('84', '84', 67.0),
  ('90', '99', 67.0),
];

/// Suggested coefficient (%) for an ATECO 2007 code, with or without dots and
/// also partial ('62', '62.01', '62.01.00'); `null` when the code is too short,
/// outside the table, or 46/47 with no digit that decides.
double? coefficientFor(String atecoCode) {
  final d = atecoCode.replaceAll(RegExp(r'\D'), '');
  for (final (lo, hi, pct) in _coefficients) {
    if (d.length < lo.length) continue; // substring would throw, slice would not
    final p = d.substring(0, lo.length);
    if (p.compareTo(lo) >= 0 && p.compareTo(hi) <= 0) return pct;
  }
  return null;
}

// ── Domain types ──────────────────────────────────────────────────────────

/// Partita IVA forfettaria profile: what the form saves, minus `id` and
/// `isDeleted` (the engine reads neither). `fundType` is one of
/// `gestione_separata | artigiani | commercianti | inarcassa | cassa` but stays a `String`:
/// on the server it is a `text` field, so an unexpected value is not a sync
/// error, and an unknown one is computed as `commercianti`.
class PivaProfileData {
  const PivaProfileData({
    required this.atecoCode,
    required this.coefficient,
    required this.startYear,
    required this.startupRate,
    required this.fundType,
    required this.fundName,
    required this.subjectiveRate,
    required this.integrativeRate,
    required this.minSubjective,
    required this.minIntegrative,
    required this.inpsReduction,
    required this.incomeCategories,
    this.declaredIncome = const {},
    this.fundYear = 0,
    this.under35 = false,
  });

  final String atecoCode;

  /// Percent, e.g. 67 — this is what counts, not [coefficientFor].
  final double coefficient;
  final int startYear;

  /// true = 5% for the first five years from [startYear].
  final bool startupRate;
  final String fundType, fundName;

  /// % of the gross income (`cassa` only).
  final double subjectiveRate;

  /// % of the compensi, charged to the client (`cassa` only).
  final double integrativeRate;

  /// Euro/year (`cassa` only).
  final double minSubjective, minIntegrative;

  /// -35% (artigiani and commercianti only).
  final bool inpsReduction;

  /// Category *names*. Never null: a database `null` or `''` is `[]` in the
  /// mapping.
  final List<String> incomeCategories;

  /// The year of enrolment in Inarcassa (0 = not said) and whether the under-35
  /// reduction was granted (`inarcassa` only).
  final int fundYear;
  final bool under35;

  /// The compensi of a concluded year (integrativo not included), as the accountant's figure, keyed
  /// by four-digit year (`'2025'`). Never null: a database `NULL` is `{}`.
  /// `containsKey` tells the two non-numbers apart: a `null` value means "derive
  /// it from the ledger" (asked and answered), an absent key "not answered".
  final Map<String, double?> declaredIncome;
}

/// A tax/contribution payment row. An official amount from the accountant
/// replaces the estimated deadline with the same `key` (see `deadlines`).
class PivaPaymentData {
  const PivaPaymentData({
    required this.id,
    required this.key,
    required this.kind,
    required this.label,
    required this.dueDate,
    required this.amount,
    required this.paidDate,
    required this.note,
    this.isDeleted = false,
  });

  final String id;

  /// `'<year>:<slot>'` of the deadline it replaces; `''` = added by hand.
  final String key;

  /// `imposta | contributi`.
  final String kind;
  final String label;

  /// A local day (only year, month and day count); `null` = no day.
  final DateTime? dueDate;
  final double amount;

  /// `null` = not paid.
  final DateTime? paidDate;
  final String note;
  final bool isDeleted;
}

// ── Compensi ──────────────────────────────────────────────────────────────

/// Euro amounts are returned rounded to the cent. This is JavaScript's
/// `Math.round(x * 100) / 100`: halves go towards +∞ (-12.5 → -12). Dart's own
/// rounding helpers move them away from zero (-13), return an int, or round the
/// exact decimal expansion instead, so this is the only rounding in the file.
double _round2(double x) {
  final v = x * 100;
  final f = v.floorToDouble();
  return (v - f >= 0.5 ? f + 1 : f) / 100;
}

/// Left to right, from 0, like the web's `reduce`: the order is part of the figure.
double _sum(Iterable<double> xs) => xs.fold(0.0, (a, b) => a + b);

/// What a bank amount is divided by to get the compensi: the integrativo is charged
/// to the client on top of the fee, so it is not income.
double _compensiDivisor(PivaProfileData p) => 1 + integrativePct(p) / 100;

/// The compensi the owner declared for [year] (integrativo NOT included: the figure of
/// the tax return), or null when the year is to be read from the ledger: a `null`
/// value, an absent key, anything not a finite number ≥ 0.
double? declaredFor(PivaProfileData profile, int year) {
  final d = profile.declaredIncome['$year'];
  return d != null && d.isFinite && d >= 0 ? d : null;
}

/// The ledger income of the profile's categories, as banked (integrativo
/// included). The sign decides, like everywhere else: [Transaction.isIncome].
/// A reimbursement of a shared expense (`reimbursesId`) is never compensi, even
/// when its expense is gone (rule of devilteo911/budgetti#36; mirror: web/src/piva.ts).
/// The model has no `isDeleted`: deleted rows never reach it.
List<Transaction> pivaIncome(List<Transaction> txns, PivaProfileData profile) => txns
    .where((t) => t.isIncome && (t.reimbursesId ?? '').isEmpty && profile.incomeCategories.contains(t.category))
    .toList();

/// 12 monthly *compensi* of [year] (local calendar month of `t.date`): each
/// month is summed as banked, then divided, then rounded.
List<double> incomeByMonth(List<Transaction> txns, PivaProfileData profile, int year) {
  final months = List<double>.filled(12, 0.0);
  for (final t in pivaIncome(txns, profile)) {
    final d = t.date.toLocal();
    if (d.year == year) months[d.month - 1] += t.amount;
  }
  final div = _compensiDivisor(profile);
  return [for (final m in months) _round2(m / div)];
}

/// Compensi of a concluded [year]: the declared figure as it is, else the ledger's
/// total. A declared year has no months.
double compensiForYear(PivaProfileData profile, List<Transaction> txns, int year) {
  final d = declaredFor(profile, year);
  return d != null ? _round2(d) : _round2(_sum(incomeByMonth(txns, profile, year)));
}

/// Integrativo collected in [year] on behalf of the cassa: gross banked minus
/// compensi (its % of the compensi, if the year is declared). 0 when nothing is split.
double integrativeCollected(List<Transaction> txns, PivaProfileData profile, int year) {
  if (_compensiDivisor(profile) == 1) return 0.0;
  final declared = declaredFor(profile, year);
  if (declared != null) return _round2((declared * integrativePct(profile)) / 100);
  final gross = _sum(
    pivaIncome(txns, profile).where((t) => t.date.toLocal().year == year).map((t) => t.amount),
  );
  return _round2(gross - _sum(incomeByMonth(txns, profile, year)));
}

/// The year whose compensi the owner should be asked for, or null. Only the
/// previous year is ever asked: the year of `now − 1`, once the partita IVA was
/// open, nothing is stored for it yet (a `null` value is an answer too) and the
/// ledger does not reach back to 1 January of it. [ledgerStart] — the first live
/// transaction of the whole ledger, any category or type, null when empty — is an
/// input because the app feeds the engine the income and tax-payment rows only.
int? askDeclaredIncome(PivaProfileData profile, DateTime? ledgerStart, DateTime now) {
  final y = now.toLocal().year - 1;
  if (y < profile.startYear || profile.declaredIncome.containsKey('$y')) return null;
  return ledgerCovers(ledgerStart, y) ? null : y;
}

/// The year whose paid tax acconti the owner should be asked for, or null: the saldo of
/// last year takes them off, and they were worked out on the year before it, which neither
/// the ledger nor a declared figure knows. Not in the opening year (none were due), and not
/// once a row is saved for either of them (0 is an answer).
int? askTaxAdvances(PivaProfileData profile, List<PivaPaymentData> payments, DateTime? ledgerStart, DateTime now) {
  final y = now.toLocal().year - 1;
  if (y <= profile.startYear || declaredFor(profile, y - 1) != null || ledgerCovers(ledgerStart, y - 1)) return null;
  return payments.any((p) => !p.isDeleted && _advances.any((slot) => p.key == '$y:$slot')) ? null : y;
}

const _advances = ['imposta_acconto1', 'imposta_acconto2'];

/// The two rows that record [total] paid as the acconti of [year], already paid on `day`.
List<({String key, String kind, String label, double amount, DateTime day})> taxAdvanceRows(int year, double total) {
  final first = _round2(total / 2);
  return [
    for (final (i, amount) in [first, _round2(total - first)].indexed)
      (
        key: '$year:${_advances[i]}',
        kind: 'imposta',
        label: 'Imposta sostitutiva · ${i == 0 ? 'Primo' : 'Secondo'} acconto $year',
        amount: amount,
        day: i == 0 ? dueDay(year, 6, 30) : dueDay(year, 11, 30),
      ),
  ];
}

/// The ledger reaches back to 1 January of [year] (local calendar): its first
/// live transaction, any category or type, falls on that day or before. An empty
/// ledger ([ledgerStart] null) covers nothing. Compared as local days, never as
/// instants (the web's `+ledgerStart < +new Date(year, 0, 2)`): 1 January 23:59
/// covers, 2 January 00:00 does not, and a UTC-flagged start reads the local one.
bool ledgerCovers(DateTime? ledgerStart, int year) => ledgerStart != null && _ord(ledgerStart) <= year * 10000 + 101;

// ponytail: linear average, diluted when the activity started mid-year; add
// seasonality from the previous year's months if that proves too rough.
/// Compensi expected for the year of [now]: what came in so far, or the average
/// of the `m` concluded months × 12 if that is more. In January (no concluded
/// month) just what came in. The project's only revenue projection.
double projectRevenue(List<Transaction> txns, PivaProfileData profile, DateTime now) {
  // `now` may arrive UTC-flagged: year and month are read on the local calendar,
  // like the web's getFullYear()/getMonth(), or 00:30 of 1 January in Rome would
  // still be December of the year before.
  final n = now.toLocal();
  final months = incomeByMonth(txns, profile, n.year);
  final m = n.month - 1;
  final sofar = _sum(months);
  return _round2(m == 0 ? sofar : max(sofar, (_sum(months.take(m)) / m) * 12));
}

// ── Stima di un anno ──────────────────────────────────────────────────────

class PivaYear {
  const PivaYear({
    required this.year,
    required this.revenue,
    required this.grossIncome,
    required this.contributionsPaid,
    required this.taxable,
    required this.tax,
    required this.contributions,
    required this.net,
  });

  final int year;

  /// Compensi.
  final double revenue;

  /// [revenue] × coefficient.
  final double grossIncome;

  /// Deducted from the income.
  final double contributionsPaid;
  final double taxable, tax;

  /// Cost to the professional.
  final double contributions;
  final double net;
}

/// Contributions of competence of [year] on [revenue] (compensi): `total` is the
/// cost to the professional, `deductible` what comes off the taxable income.
({double total, double deductible}) _contributionsOf(
  PivaProfileData p,
  double revenue,
  int year,
) {
  final r = _rulesFor(year);
  final gross = (revenue * p.coefficient) / 100;
  if (p.fundType == 'gestione_separata') {
    final c = (min(gross, r.gsMax) * r.gsRate) / 100;
    return (total: c, deductible: c);
  }
  if (p.fundType == 'inarcassa') {
    final i = _inarcassaOf(p, revenue, year);
    final deductible = i.subjective + (i.maternity.$1 + i.maternity.$2);
    // as below: only what the clients' 4% leaves short of the minimum is a cost
    return (total: deductible + i.integrative - (revenue * integrativePct(p)) / 100, deductible: deductible);
  }
  if (p.fundType == 'cassa') {
    // The integrativo charged to clients is a pass-through: only what is short
    // of the minimum comes out of the professional's pocket, and not deductible.
    final subjective = max(p.minSubjective, (gross * p.subjectiveRate) / 100);
    final shortfall = max(0.0, p.minIntegrative - (revenue * p.integrativeRate) / 100);
    return (total: subjective + shortfall, deductible: subjective);
  }
  final pct = p.fundType == 'artigiani' ? r.artRate : r.comRate;
  final ivs =
      (r.minimale * pct) / 100 +
      (max(0.0, min(gross, r.band) - r.minimale) * pct) / 100 +
      (max(0.0, gross - r.band) * (pct + r.overBandPoints)) / 100;
  final c = (p.inpsReduction ? ivs * (1 - r.reductionPct / 100) : ivs) + r.maternity;
  return (total: c, deductible: c);
}

/// Tax and contributions of [year] on [revenue] (compensi). [contributionsPaid]
/// is what is deducted from the income (cash principle); omitted, the year's own
/// deductible contributions stand in for it — the "at regime" approximation.
/// The coefficient is the profile's, never [coefficientFor]'s suggestion. Every
/// derived field starts from the already rounded ones, as in the web.
PivaYear estimateYear(
  PivaProfileData profile,
  double revenue,
  int year, [
  double? contributionsPaid,
]) {
  if (year < profile.startYear) {
    return PivaYear(
      year: year,
      revenue: 0,
      grossIncome: 0,
      contributionsPaid: 0,
      taxable: 0,
      tax: 0,
      contributions: 0,
      net: 0,
    );
  }
  final c = _contributionsOf(profile, revenue, year);
  final grossIncome = _round2((revenue * profile.coefficient) / 100);
  final paid = _round2(contributionsPaid ?? c.deductible);
  final taxable = _round2(max(0.0, grossIncome - paid));
  final tax = _round2(taxable * taxRate(profile, year));
  final contributions = _round2(c.total);
  return PivaYear(
    year: year,
    revenue: _round2(revenue),
    grossIncome: grossIncome,
    contributionsPaid: paid,
    taxable: taxable,
    tax: tax,
    contributions: contributions,
    net: _round2(revenue - tax - contributions),
  );
}

// ── Calendario stimato ────────────────────────────────────────────────────

/// One row of the calendar: an estimate, or the accountant's saved amount that
/// replaced it.
class PivaDeadline {
  const PivaDeadline({
    required this.key,
    required this.kind,
    required this.label,
    required this.dueDate,
    required this.amount,
    required this.estimated,
    required this.paidDate,
    required this.paymentId,
    required this.note,
    this.parts = const [],
    this.credit = 0,
    this.remaining,
  });

  /// `'<law year>:<slot>'`, e.g. `'2026:imposta_saldo'`; `''` = added by hand.
  final String key;

  /// `imposta | contributi`.
  final String kind;
  final String label;

  /// Local calendar day (only year, month and day count); `null` = no day (an
  /// official row saved without one).
  final DateTime? dueDate;
  final double amount;

  /// `false` once an official row of `piva_payments` stands behind it.
  final bool estimated;

  /// `null` = not paid.
  final DateTime? paidDate;

  /// `null` = no saved row behind it.
  final String? paymentId;

  /// `''` for the estimates.
  final String note;

  /// What the linked expenses paid of this row, by local day (the row's part of each one).
  final List<({DateTime day, double amount})> parts;

  /// Tax credit of the year before already taken off [amount] (estimated rows only).
  final double credit;

  /// What is left to pay, when it is not the whole [amount].
  final double? remaining;

  PivaDeadline _with({
    List<({DateTime day, double amount})>? parts,
    double? credit,
    double? remaining,
    DateTime? paidDate,
  }) => PivaDeadline(
    key: key,
    kind: kind,
    label: label,
    dueDate: dueDate,
    amount: amount,
    estimated: estimated,
    paidDate: paidDate ?? this.paidDate,
    paymentId: paymentId,
    note: note,
    parts: parts ?? this.parts,
    credit: credit ?? this.credit,
    remaining: remaining ?? this.remaining,
  );
}

/// What is still owed on a row or on a whole commitment.
double owed(PivaDeadline d) => d.paidDate != null ? 0.0 : d.remaining ?? d.amount;

/// The statutory deadline `day`/`month` (1–12) of [year]. A deadline on a
/// Saturday or Sunday slides to the Monday after: art. 7 c. 1 lett. h D.L.
/// 70/2011. National holidays are not handled because none of the dates
/// generated here (16/02, 16/05, 30/06, 20/08, 30/09, 16/11, 30/11) is one, and
/// Easter Monday (23/03–26/04) cannot fall on any of them. The weekday is read
/// on a UTC date, so it is the same in every time zone; the result is built with
/// the local constructor, which carries the extra days over on the calendar —
/// adding a time span to a local date would land at 23:00 of the day before
/// across the clock change back to winter time.
DateTime dueDay(int year, int month, int day) {
  final wd = DateTime.utc(year, month, day).weekday;
  return DateTime(
    year,
    month,
    day + (wd == DateTime.saturday ? 2 : wd == DateTime.sunday ? 1 : 0),
  );
}

/// First and second acconto of the imposta sostitutiva on [base] (the tax of the
/// year before). Under `accontoMin` none; if the first rate would not exceed
/// `accontoFirstMin` everything is paid at once, in the second. Thresholds from
/// the table's first entry: the same in every year, and a base has no year to
/// look them up by.
(double, double) splitAcconto(double base) {
  final r = _rules.values.first;
  if (base < r.accontoMin) return (0.0, 0.0);
  if (base / 2 <= r.accontoFirstMin) return (0.0, base);
  final first = _round2(base / 2);
  return (first, _round2(base - first));
}

/// What comes off the income of [year]: the contributions rows (not the
/// integrativo, which is a pass-through). What linked expenses paid counts on their day;
/// the rest on the row's — `paidDate` if set, else `dueDate`. Run on the merged calendar,
/// so the accountant's amounts win; the estimated tax deadlines use this same rule.
double contributionsDeductible(List<PivaDeadline> rows, int year) => _round2(
  _sum(
    rows.where((d) => d.kind == 'contributi' && !isPassThrough(d)).map((d) {
      final rest = d.amount - _sum(d.parts.map((p) => p.amount));
      return _sum(d.parts.where((p) => p.day.year == year).map((p) => p.amount)) +
          // a row with neither a paidDate nor a dueDate has no year and counts nowhere
          ((d.paidDate ?? d.dueDate)?.year == year ? rest : 0.0);
    }),
  ),
);

// ── Calendario: righe stimate e importi salvati ───────────────────────────

/// Compensi of [year] as the calendar sees them: the declared figure, else the
/// ledger total, for a concluded year ([compensiForYear]); the projection for the
/// year of [now], 0 for later years and for those before the opening.
double _compensiOf(PivaProfileData p, List<Transaction> txns, int year, DateTime now) {
  if (year < p.startYear || year > now.year) return 0.0;
  return year == now.year ? projectRevenue(txns, p, now) : compensiForYear(p, txns, year);
}

/// One slot of the calendar: the statutory date of each slot, the only place
/// these dates are written. [slides] is false for the cassa's two 31/12
/// deadlines: they must stay in their year, or the deduction would move by one.
class _Slot {
  const _Slot(this.slot, this.month, this.day, this.amount, this.item, {this.slides = true});

  final String slot, item;
  final int month, day;
  final double amount;
  final bool slides;
}

/// The estimated rows of [slots] with law year [year]; amounts ≤ 0 make no row.
List<PivaDeadline> _estimatedRows(String kind, String prefix, int year, List<_Slot> slots) => [
  for (final s in slots)
    PivaDeadline(
      key: '$year:${s.slot}',
      kind: kind,
      label: '$prefix · ${s.item}',
      dueDate: s.slides ? dueDay(year, s.month, s.day) : DateTime(year, s.month, s.day),
      amount: _round2(s.amount),
      estimated: true,
      paidDate: null,
      paymentId: null,
      note: '',
    ),
].where((d) => d.amount > 0).toList();

/// Estimated contributions rows with law year [year] (the web's `Y`). Depends
/// only on the compensi and the table, never on the tax. `c(y)` below is the
/// contribution of competence of `y`, 0 before the opening.
List<PivaDeadline> _contributionRows(PivaProfileData p, double Function(int) comp, int year) {
  if (year < p.startYear) return [];
  bool open(int y) => y >= p.startYear;
  final prefix = switch (p.fundType) {
    'gestione_separata' => 'Gestione Separata',
    'artigiani' => 'INPS Artigiani',
    'inarcassa' => 'Inarcassa',
    'cassa' => p.fundName.isEmpty ? 'Cassa' : p.fundName,
    // the web labels an unknown fund `undefined · …`: the one declared difference
    _ => 'INPS Commercianti',
  };

  if (p.fundType == 'inarcassa') {
    // Minimi and maternità of the year in two halves; at its end the conguaglio of the
    // year before, which is what its compensi ask for less the minimi already paid.
    final m = _inarcassaOf(p, 0, year);
    double half(double x) => _round2(x / 2);
    List<_Slot> both(int n, int month) {
      double of(double x) => n == 1 ? half(x) : x - half(x);
      return [
        _Slot('minimi${n}_soggettivo', month, 30, of(m.minSubjective), 'Minimo soggettivo $year'),
        _Slot('minimi${n}_integrativo', month, 30, of(m.minIntegrative), 'Minimo integrativo $year'),
        _Slot('minimi${n}_maternita', month, 30, n == 1 ? m.maternity.$1 : m.maternity.$2, 'Maternità $year'),
      ];
    }

    final before = year - 1, last = _inarcassaOf(p, comp(before), before);
    return _estimatedRows('contributi', prefix, year, [
      ...both(1, 6),
      ...both(2, 9),
      _Slot(
        'contributi_saldo',
        12,
        31,
        open(before) ? _round2(last.subjective) - last.minSubjective : 0.0,
        'Soggettivo $before',
        slides: false,
      ),
      _Slot(
        'contributi_integrativo',
        12,
        31,
        open(before) ? _round2(last.integrative) - last.minIntegrative : 0.0,
        'Integrativo $before',
        slides: false,
      ),
    ]);
  }

  if (p.fundType == 'cassa') {
    // Generic calendar — every cassa has its own, the accountant's row corrects it.
    double subjective(int y) => open(y) ? _contributionsOf(p, comp(y), y).deductible : 0.0;
    return _estimatedRows('contributi', prefix, year, [
      _Slot('contributi_minimi', 9, 30, p.minSubjective, 'Contributi minimi $year'),
      _Slot('contributi_saldo', 12, 31, subjective(year - 1) - p.minSubjective, 'Saldo ${year - 1}', slides: false),
      _Slot(
        'contributi_integrativo',
        12,
        31,
        open(year - 1) ? max(p.minIntegrative, (p.integrativeRate * comp(year - 1)) / 100) : 0.0,
        'Contributo integrativo ${year - 1}',
        slides: false,
      ),
    ]);
  }

  double c(int y) => open(y) ? _round2(_contributionsOf(p, comp(y), y).total) : 0.0;
  final fixed = p.fundType != 'gestione_separata';
  // Contribution on the minimale (reduction and maternità included), 0 for the GS.
  double fisso(int y) => fixed && open(y) ? _round2(_contributionsOf(p, 0, y).total) : 0.0;
  // What saldo and acconti settle: all of it for the GS, the part above the fisso
  // for artigiani/commercianti.
  double quota(int y) => c(y) - fisso(y);
  // Total acconti of `y`: GS 80% of the contribution of y−1 (already rounded);
  // artigiani/commercianti the excess recomputed on the compensi of y−1 with the
  // rules of y (fonte secondaria).
  double acconti(int y) => !open(y)
      ? 0.0
      : fixed
      ? _round2(_contributionsOf(p, comp(y - 1), y).total) - fisso(y)
      : _round2((_rulesFor(y).gsAccontoPct * c(y - 1)) / 100);
  final half = _round2(acconti(year) / 2);
  _Slot rate(int n, int y, String slot, int month, int day) =>
      _Slot(slot, month, day, fisso(y) / 4, 'Rata fissa $n/4 $y');

  return _estimatedRows('contributi', prefix, year, [
    if (fixed) ...[
      rate(4, year - 1, 'contributi_fissi4', 2, 16),
      rate(1, year, 'contributi_fissi1', 5, 16),
      rate(2, year, 'contributi_fissi2', 8, 20),
      rate(3, year, 'contributi_fissi3', 11, 16),
    ],
    _Slot('contributi_saldo', 6, 30, quota(year - 1) - acconti(year - 1), 'Saldo ${year - 1}'),
    _Slot('contributi_acconto1', 6, 30, half, 'Primo acconto $year'),
    _Slot('contributi_acconto2', 11, 30, half, 'Secondo acconto $year'),
  ]);
}

/// Estimated imposta sostitutiva rows for the law years [from] … [to], and the credit
/// each of those years starts with. `deducibili(y)` is what is deducted from the income
/// of y (see [contributionsDeductible]), `saved(key)` the official amount of a row, if any.
///
/// The saldo of y takes off the acconti of y: the official amounts where there are some, else
/// the estimated ones. When they are more than the tax, the difference is a credit: it comes
/// off the next tax rows, in order, until it runs out (an acconto covered by the credit still
/// counts as paid). An official row is what is really due, credit already considered: it is
/// never lowered; a saldo > 0 means there was no credit, a 0 leaves the estimated credit.
({List<PivaDeadline> rows, List<({int year, double amount})> credits}) _taxRows(
  PivaProfileData p,
  double Function(int) comp,
  int from,
  int to,
  double Function(int) deducibili,
  double? Function(String) saved,
) {
  double imposta(int y) => estimateYear(p, comp(y), y, deducibili(y)).tax;
  List<double> nominal(int y) {
    final (a, b) = splitAcconto(imposta(y - 1));
    return [saved('$y:${_advances[0]}') ?? a, saved('$y:${_advances[1]}') ?? b];
  }

  final credits = <({int year, double amount})>[];
  final rows = <PivaDeadline>[];
  var credit = 0.0;
  for (var y = from; y <= to; y++) {
    final used = <String, double>{};
    final balance = imposta(y - 1) - _sum(nominal(y - 1));
    final saldo = saved('$y:imposta_saldo');
    final closed = saldo != null && saldo > 0;
    final due = closed ? saldo : max(0.0, balance - credit);
    if (balance > 0) used['imposta_saldo'] = min(credit, balance);
    credit = closed ? 0.0 : _round2(max(0.0, credit - balance));
    if (credit > 0) credits.add((year: y - 1, amount: credit));
    final slots = [_Slot('imposta_saldo', 6, 30, due, 'Saldo ${y - 1}')];
    final acconti = nominal(y);
    for (final (i, slot) in _advances.indexed) {
      final u = saved('$y:$slot') == null ? min(credit, acconti[i]) : 0.0;
      credit = _round2(credit - u);
      used[slot] = u;
      slots.add(
        _Slot(
          slot,
          i == 0 ? 6 : 11,
          30,
          acconti[i] - u,
          i == 0
              ? 'Primo acconto $y'
              : acconti[0] > 0
              ? 'Secondo acconto $y'
              : 'Acconto $y',
        ),
      );
    }
    for (final row in _estimatedRows('imposta', 'Imposta sostitutiva', y, slots)) {
      final u = _round2(used[row.key.substring(5)] ?? 0.0);
      rows.add(u > 0 ? row._with(credit: u) : row);
    }
  }
  return (rows: rows, credits: credits);
}

/// The local day of a stored instant (UTC or local), `null` stays `null`.
DateTime? _day(DateTime? d) {
  if (d == null) return null;
  final l = d.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// The estimated rows with the saved `piva_payments` rows folded in. A live row
/// whose non-empty `key` is that of an estimated row replaces it (amount, kind,
/// dates, note from the row; label from the row if it has one, else the
/// estimate's); any other live row is added as it is. Of several rows with the
/// same key the last wins and the others are added, so no saved row vanishes.
/// Deleted rows are ignored; neither input is mutated.
List<PivaDeadline> _mergePayments(List<PivaDeadline> estimated, List<PivaPaymentData> payments) {
  final live = payments.where((p) => !p.isDeleted).toList();
  final winner = <String, int>{};
  for (var i = 0; i < live.length; i++) {
    if (live[i].key.isNotEmpty) winner[live[i].key] = i;
  }
  final keys = {for (final d in estimated) d.key};
  // A row that replaces an estimate keeps the estimate's day when it has none of
  // its own; one with nothing behind it has no day.
  PivaDeadline fromRow(PivaPaymentData p, String label, DateTime? due) => PivaDeadline(
    key: p.key,
    kind: p.kind,
    label: p.label.isEmpty ? label : p.label,
    dueDate: _day(p.dueDate) ?? due,
    amount: p.amount,
    estimated: false,
    paidDate: _day(p.paidDate),
    paymentId: p.id,
    note: p.note,
  );
  final replaced = [
    for (final d in estimated)
      if (winner[d.key] case final i?) fromRow(live[i], d.label, d.dueDate) else d,
  ];
  final added = [
    for (var i = 0; i < live.length; i++)
      if (!(keys.contains(live[i].key) && winner[live[i].key] == i)) fromRow(live[i], '', null),
  ];
  return [...replaced, ...added];
}

/// By day, a row with no day goes last. Ties are the caller's business: the
/// order is only meaningful together with the generation index (see `deadlines`).
int _byDueDate(PivaDeadline a, PivaDeadline b) {
  final x = a.dueDate, y = b.dueDate;
  if (x == null && y == null) return 0;
  if (x == null) return 1;
  if (y == null) return -1;
  return _ord(x).compareTo(_ord(y));
}

/// The calendar: every deadline with law date in the years of `now` − 1, `now`
/// and `now` + 1, plus every live row of [payments] (once), by `dueDate` (ties
/// keep generation order: tax before contributions, saldo before acconti, saved
/// rows without an estimate last; a row with no day goes after all the others).
/// Contributions are generated for `now` − 3 … `now` + 1 because the tax of year
/// y deducts what was paid in y.
///
/// Two rules on the accountant's amounts. An official amount of *contributions*
/// enters the deduction ([contributionsDeductible]), so it moves the estimated
/// tax of its year and, through the saldo and the acconti, of the next ones. An
/// official *acconto* of the tax is what the saldo of its year takes off ([_taxRows]);
/// any other official amount of tax replaces its own row and nothing else.
///
/// The expenses linked to a commitment are then spread over its rows ([_withParts]).
List<PivaDeadline> deadlines(
  PivaProfileData profile,
  List<Transaction> txns,
  List<PivaPaymentData> payments,
  DateTime now,
) => _calendar(profile, txns, payments, now).rows;

/// The latest estimated tax credit, or null: `amount` is what the acconti of `year` left over
/// its tax, already taken off the tax rows that follow. In January the running year has no
/// concluded month to project, so it would read as all credit: it is left out.
({int year, double amount})? taxCredit(
  PivaProfileData profile,
  List<Transaction> txns,
  List<PivaPaymentData> payments,
  DateTime now,
) {
  final n = now.toLocal();
  final last = n.year - (n.month == 1 ? 1 : 0);
  return _calendar(profile, txns, payments, now).credits.where((c) => c.year <= last).lastOrNull;
}

({List<PivaDeadline> rows, List<({int year, double amount})> credits}) _calendar(
  PivaProfileData profile,
  List<Transaction> txns,
  List<PivaPaymentData> payments,
  DateTime now,
) {
  final n = now.toLocal(); // local calendar, as in projectRevenue
  final year = n.year;
  // Each year's compensi is a pass over the whole ledger and the generators ask
  // for it dozens of times: compute it once per call (per call, not per module,
  // so the module stays pure).
  final memo = <int, double>{};
  double comp(int y) => memo.putIfAbsent(y, () => _compensiOf(profile, txns, y, n));
  final contributions = {for (var y = year - 3; y <= year + 1; y++) y: _contributionRows(profile, comp, y)};
  final links = _linkedExpenses(txns);
  final merged = _withParts(_mergePayments([for (final part in contributions.values) ...part], payments), links);
  final deducted = <int, double>{};
  double deducibili(int y) => deducted.putIfAbsent(y, () => contributionsDeductible(merged, y));
  final official = {
    for (final p in payments)
      if (!p.isDeleted && p.key.isNotEmpty) p.key: p.amount,
  };
  final tax = _taxRows(profile, comp, year - 1, year + 1, deducibili, (key) => official[key]);
  final estimated = [
    for (final y in [year - 1, year, year + 1]) ...[
      ...tax.rows.where((d) => d.key.startsWith('$y:')),
      ...contributions[y]!,
    ],
  ];
  return (rows: _sortByDueDate(_withParts(_mergePayments(estimated, payments), links)), credits: tax.credits);
}

/// The sort is on (generation index, row) pairs with the index as tiebreak: Dart's List.sort
/// is not guaranteed stable (and short lists, which use an insertion sort, would hide it).
List<T> _sortByDueDate<T extends PivaDeadline>(List<T> rows) {
  final indexed = rows.indexed.toList()
    ..sort((a, b) {
      final c = _byDueDate(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final (_, d) in indexed) d];
}

// ── Impegni fiscali ───────────────────────────────────────────────────────
// What is owed to one body on one due date: the rows of the calendar it is made of, and the
// expenses that pay it. A payment is linked to ONE commitment, never to a row of it: one F24 or
// one Inarcassa notice covers several rows (docs/adr/0003 of the monorepo).

/// Slots due together with another one: slot → the slot that names their commitment.
const _together = {
  'imposta_acconto1': 'imposta_saldo',
  'contributi_acconto1': 'contributi_saldo',
  'contributi_integrativo': 'contributi_saldo',
  'minimi1_soggettivo': 'minimi1',
  'minimi1_integrativo': 'minimi1',
  'minimi1_maternita': 'minimi1',
  'minimi2_soggettivo': 'minimi2',
  'minimi2_integrativo': 'minimi2',
  'minimi2_maternita': 'minimi2',
};

/// The commitment a row belongs to, the value of `transactions.taxCommitmentId`. It comes from
/// the law year and the slot, never from the date: moving a due date keeps its payments. A row
/// added by hand is a commitment of its own, named by its id.
String commitmentId(PivaDeadline d) {
  if (d.key.isEmpty) return d.paymentId ?? '';
  final i = d.key.indexOf(':');
  if (i < 0) return d.key;
  final slot = d.key.substring(i + 1);
  return '${d.key.substring(0, i)}:${_together[slot] ?? slot}';
}

/// The expenses that pay a commitment, by commitment, oldest first.
Map<String, List<Transaction>> _linkedExpenses(List<Transaction> txns) {
  final m = <String, List<Transaction>>{};
  for (final t in txns) {
    final id = t.taxCommitmentId ?? '';
    if (id.isEmpty || !t.isExpense) continue;
    (m[id] ??= []).add(t);
  }
  return {
    for (final MapEntry(:key, :value) in m.entries)
      key: [
        for (final (_, t)
            in value.indexed.toList()..sort((a, b) {
              final c = a.$2.date.compareTo(b.$2.date);
              return c != 0 ? c : a.$1.compareTo(b.$1);
            }))
          t,
      ],
  };
}

Map<String, List<PivaDeadline>> _grouped(List<PivaDeadline> rows) {
  final m = <String, List<PivaDeadline>>{};
  for (final d in rows) {
    (m[commitmentId(d)] ??= []).add(d);
  }
  return m;
}

const _cent = 0.005;

/// Every linked expense spread over the rows of its commitment, in proportion to their amounts
/// and never beyond the total: what exceeds it (interest, fees) pays no row. A row marked paid
/// by hand keeps its `paidDate`, which then covers what the links left.
List<PivaDeadline> _withParts(List<PivaDeadline> rows, Map<String, List<Transaction>> links) {
  final parts = Map<PivaDeadline, List<({DateTime day, double amount})>>.identity();
  for (final MapEntry(key: id, value: items) in _grouped(rows).entries) {
    final total = _sum(items.map((d) => d.amount));
    var left = total;
    for (final t in links[id] ?? const <Transaction>[]) {
      final amount = min(left, t.amount.abs());
      if (amount <= 0) break;
      left -= amount;
      for (final d in items) {
        (parts[d] ??= []).add((day: _day(t.date)!, amount: (amount * d.amount) / total));
      }
    }
  }
  return [
    for (final d in rows)
      if (parts[d] case final p?) _paidBy(d, p) else d,
  ];
}

PivaDeadline _paidBy(PivaDeadline d, List<({DateTime day, double amount})> p) {
  final left = d.amount - _sum(p.map((x) => x.amount));
  return d._with(
    parts: p,
    remaining: d.paidDate != null || left < _cent ? 0.0 : _round2(left),
    paidDate: d.paidDate ?? (left < _cent ? p.last.day : null),
  );
}

/// A tax commitment reads like one deadline (`key` is its id), so everything that works on a
/// deadline — state, totals, reminders — works on it. `paidDate` is set once it is settled.
class PivaCommitment extends PivaDeadline {
  const PivaCommitment({
    required super.key,
    required super.kind,
    required super.label,
    required super.dueDate,
    required super.amount,
    required super.estimated,
    required super.paidDate,
    required super.paymentId,
    required super.note,
    required super.credit,
    required super.remaining,
    required this.items,
    required this.payments,
    required this.paid,
    required this.surplus,
  });

  @override
  double get remaining => super.remaining!;

  final List<PivaDeadline> items;

  /// The linked expenses, oldest first.
  final List<Transaction> payments;

  /// What the linked expenses add up to, beyond the amount too.
  final double paid;

  /// Paid beyond the amount: interest, fees.
  final double surplus;
}

/// The rows of [deadlines] as commitments, by date.
List<PivaCommitment> commitments(List<PivaDeadline> rows, List<Transaction> txns) {
  final links = _linkedExpenses(txns);
  return _sortByDueDate([
    for (final MapEntry(:key, value: items) in _grouped(rows).entries) _commitment(key, items, links[key] ?? const []),
  ]);
}

PivaCommitment _commitment(String key, List<PivaDeadline> items, List<Transaction> payments) {
  final amount = _round2(_sum(items.map((d) => d.amount)));
  final paid = _round2(_sum(payments.map((t) => t.amount.abs())));
  final open = items.where((d) => d.paidDate == null).toList();
  final days = [
    for (final d in open.isEmpty ? items : open) ?d.dueDate,
  ]..sort((a, b) => _ord(a).compareTo(_ord(b)));
  final paidDays = [for (final d in items) ?d.paidDate]..sort((a, b) => _ord(a).compareTo(_ord(b)));
  return PivaCommitment(
    key: key,
    kind: items.first.kind,
    label: _commitmentLabel(key, items),
    dueDate: days.firstOrNull,
    amount: amount,
    estimated: items.any((d) => d.estimated),
    note: {for (final d in items) if (d.note.isNotEmpty) d.note}.join(' · '),
    paidDate: open.isEmpty ? paidDays.last : null,
    paymentId: items.map((d) => d.paymentId).nonNulls.firstOrNull,
    credit: _round2(_sum(items.map((d) => d.credit))),
    items: items,
    payments: payments,
    paid: paid,
    remaining: _round2(_sum(open.map(owed))),
    surplus: _round2(max(0.0, paid - amount)),
  );
}

/// One row: its own label. Several: the body, then what they are together.
String _commitmentLabel(String id, List<PivaDeadline> items) {
  if (items.length == 1) return items.first.label;
  final body = items.first.label.split(' · ').first;
  final [year, slot] = id.split(':');
  if (slot == 'minimi1' || slot == 'minimi2') return '$body · Minimi $year, rata ${slot.substring(6)}/2';
  if (items.any((d) => d.key.endsWith(':contributi_integrativo'))) return '$body · Conguaglio ${int.parse(year) - 1}';
  return '$body · ${items.map(itemName).join(' + ')}';
}

/// What a row is inside its commitment: its label without the body it is paid to.
String itemName(PivaDeadline d) {
  final i = d.label.indexOf(' · ');
  return i < 0 ? d.label : d.label.substring(i + 3);
}

/// The amounts that close a commitment at what was really paid («Considera saldato»): `paid`
/// spread over the rows in proportion, to the cent. Saved as official amounts, no flag — like
/// the write-off of a shared expense.
List<double> settledAmounts(PivaCommitment c) => spreadAmount(c, c.paid);

/// [total] spread over the rows of [c] in proportion to their amounts, to the cent: the last
/// one takes the rounding. A commitment of zeros gives it all to the last.
List<double> spreadAmount(PivaCommitment c, double total) {
  var left = total;
  return [
    for (final (i, d) in c.items.indexed)
      () {
        final a = i == c.items.length - 1
            ? _round2(left)
            : _round2(c.amount > 0 ? (total * d.amount) / c.amount : 0.0);
        left -= a;
        return a;
      }(),
  ];
}

/// The all-estimated calendar: [deadlines] with no saved rows.
List<PivaDeadline> schedule(PivaProfileData profile, List<Transaction> txns, DateTime now) =>
    deadlines(profile, txns, const [], now);

// ── Stato delle scadenze ──────────────────────────────────────────────────
// Read-only helpers for the screen. "Today" comes in as a `DateTime` of which
// only the local day counts, so they stay pure.

/// The ordinal of the local day of [d]: sorts exactly like the web's
/// `YYYY-MM-DD` string and does not depend on the time of day, the UTC flag or a
/// clock change. The engine never compares two instants.
int _ord(DateTime d) {
  final l = d.toLocal();
  return l.year * 10000 + l.month * 100 + l.day;
}

enum DeadlineState { paid, due, partial, overdue, unrecorded }

/// [today]: only its local day counts. A deadline falling today is not past yet,
/// and one with no day at all (an official row saved without one) cannot be
/// past: it is `due`. Past and unpaid, it is `overdue` if someone entered an
/// amount for it (official), `unrecorded` if it is still only an estimate:
/// nobody ever recorded it here, and the owner has most likely paid it already.
/// Paid in part and past, it is `partial`: it goes on in instalments, so it is never overdue.
DeadlineState deadlineState(PivaDeadline d, DateTime today) {
  if (d.paidDate != null) return DeadlineState.paid;
  final due = d.dueDate;
  if (due == null || _ord(due) >= _ord(today)) return DeadlineState.due;
  if ((d.remaining ?? d.amount) < d.amount) return DeadlineState.partial;
  return d.estimated ? DeadlineState.unrecorded : DeadlineState.overdue;
}

/// What the screen adds up, all of it unpaid ([owed]): `upcoming` is what falls due from
/// today (a commitment going on in instalments included) to the end of the year of [today] (the integrativo included, it leaves
/// the account all the same), `overdue` the official amounts past their day,
/// `unrecorded` the estimates past their day. `count` is how many rows each sum
/// is made of.
({double upcoming, double overdue, double unrecorded, ({int upcoming, int overdue, int unrecorded}) count})
deadlineTotals(List<PivaDeadline> rows, DateTime today) {
  final year = today.toLocal().year;
  List<PivaDeadline> inState(DeadlineState s) => rows.where((d) => deadlineState(d, today) == s).toList();
  // a due row with no day counts as upcoming
  final upcoming = [
    ...inState(DeadlineState.partial),
    ...inState(DeadlineState.due).where((d) => (d.dueDate?.year ?? year) == year),
  ];
  final overdue = inState(DeadlineState.overdue);
  final unrecorded = inState(DeadlineState.unrecorded);
  double total(List<PivaDeadline> xs) => _round2(_sum(xs.map(owed)));
  return (
    upcoming: total(upcoming),
    overdue: total(overdue),
    unrecorded: total(unrecorded),
    count: (upcoming: upcoming.length, overdue: overdue.length, unrecorded: unrecorded.length),
  );
}

/// True for the integrativo slots only (the minimum one of Inarcassa too): money
/// collected for the cassa, not a cost and not deductible. The screen asks it here and nowhere else.
bool isPassThrough(PivaDeadline d) => d.key.endsWith('_integrativo');

// ── Profile form ──────────────────────────────────────────────────────────
// The validation of the profile form lives here, not in the sheet, so the unit
// tests can reach it. Its bounds (100 %, the first plausible opening year) are
// form sanity, not fiscal figures: those stay in the table at the top. The web
// answers with an English message; here the answer is a code and the sheet
// translates it — the rules and their order are the same.

/// The profile form as its state holds it: text for the numbers, booleans for
/// the checkboxes.
class ProfileFormValues {
  const ProfileFormValues({
    required this.atecoCode,
    required this.coefficient,
    required this.startYear,
    required this.startupRate,
    required this.fundType,
    required this.fundName,
    required this.subjectiveRate,
    required this.integrativeRate,
    required this.minSubjective,
    required this.minIntegrative,
    required this.inpsReduction,
    required this.incomeCategories,
    required this.declaredIncome,
    this.fundYear = '',
    this.under35 = false,
  });

  final String atecoCode, coefficient, startYear;
  final bool startupRate;
  final String fundType, fundName;
  final String subjectiveRate, integrativeRate, minSubjective, minIntegrative;
  final bool inpsReduction;
  final List<String> incomeCategories;

  final String fundYear;
  final bool under35;

  /// Not a field of the form: the profile's declared income, carried to the save
  /// untouched. Required so that no save can forget it and erase the figure.
  final Map<String, double?> declaredIncome;
}

/// What the form saves: the twelve fields of the profile plus the declared
/// income, typed, with neither `userId` nor `lastUpdated` — the write stamps
/// those.
class PivaProfileInput {
  const PivaProfileInput({
    required this.atecoCode,
    required this.coefficient,
    required this.startYear,
    required this.startupRate,
    required this.fundType,
    required this.fundName,
    required this.subjectiveRate,
    required this.integrativeRate,
    required this.minSubjective,
    required this.minIntegrative,
    required this.inpsReduction,
    required this.incomeCategories,
    required this.declaredIncome,
    required this.fundYear,
    required this.under35,
  });

  final String atecoCode;
  final double coefficient;
  final int startYear;
  final bool startupRate;
  final String fundType, fundName;
  final double subjectiveRate, integrativeRate, minSubjective, minIntegrative;
  final bool inpsReduction;
  final List<String> incomeCategories;

  final int fundYear;
  final bool under35;

  /// Written as given, `{}` included: a save that dropped it would erase the
  /// figure the web (or an earlier answer) put there.
  final Map<String, double?> declaredIncome;
}

/// The first rule the form broke, in the order the rules run.
enum ProfileFormError {
  atecoCode,
  coefficient,
  startYear,
  fundType,
  subjectiveRate,
  integrativeRate,
  minimums,
  fundYear,
  incomeCategories,
}

const _fundTypes = ['gestione_separata', 'artigiani', 'commercianti', 'inarcassa', 'cassa'];
const _firstYear = 1950;

({PivaProfileInput? profile, ProfileFormError? error}) _fail(ProfileFormError e) => (profile: null, error: e);

/// A percentage in (0, 100], or in [0, 100] with [zeroOk].
bool _validPct(double n, {bool zeroOk = false}) => n <= 100 && (zeroOk ? n >= 0 : n > 0);

/// An optional amount: blank reads as 0, anything else as [parseAmount].
double? _optionalAmount(String s) {
  if (s.trim().isEmpty) return 0.0;
  final v = parseAmount(s);
  // '-0' reads as -0.0, which Dart prints "-0.0" where JavaScript prints 0:
  // adding 0.0 turns it into 0.0 and leaves every other value as it is.
  return v == null ? null : v + 0.0;
}

/// The form's values as a profile to save, or the first error in field order.
/// Numbers are read with [parseAmount] (comma or dot, a leading sign kept so it
/// can be rejected). Only a `cassa` keeps its own fields: for any other fund the
/// hidden ones are saved as '' / 0 whatever they hold, and the INPS reduction
/// only counts for artigiani and commercianti. Exactly one of the two fields of
/// the result is set. The declared income is not a field of the form: its map
/// passes through untouched (copied, entry for entry, `null` values included).
/// The previous year's field has its own rule, [declaredFromForm], which the
/// caller applies to the map before it comes here.
({PivaProfileInput? profile, ProfileFormError? error}) parseProfileForm(ProfileFormValues f, DateTime now) {
  final atecoCode = f.atecoCode.trim();
  if (!RegExp(r'^\d{2}(\.?\d{1,2}){0,2}$').hasMatch(atecoCode)) return _fail(ProfileFormError.atecoCode);

  final coefficient = parseAmount(f.coefficient);
  if (coefficient == null || !_validPct(coefficient)) return _fail(ProfileFormError.coefficient);

  final year = f.startYear.trim();
  final startYear = RegExp(r'^\d{4}$').hasMatch(year) ? int.parse(year) : null;
  // `now` may arrive UTC-flagged: the year is the local one, like the web's getFullYear().
  if (startYear == null || startYear < _firstYear || startYear > now.toLocal().year) {
    return _fail(ProfileFormError.startYear);
  }

  final fundType = f.fundType;
  if (!_fundTypes.contains(fundType)) return _fail(ProfileFormError.fundType);

  var cassa = (fundName: '', subjectiveRate: 0.0, integrativeRate: 0.0, minSubjective: 0.0, minIntegrative: 0.0);
  if (fundType == 'cassa') {
    final subjectiveRate = parseAmount(f.subjectiveRate);
    if (subjectiveRate == null || !_validPct(subjectiveRate)) return _fail(ProfileFormError.subjectiveRate);
    final integrativeRate = _optionalAmount(f.integrativeRate);
    if (integrativeRate == null || !_validPct(integrativeRate, zeroOk: true)) {
      return _fail(ProfileFormError.integrativeRate);
    }
    final minSubjective = _optionalAmount(f.minSubjective);
    final minIntegrative = _optionalAmount(f.minIntegrative);
    if (minSubjective == null || minSubjective < 0 || minIntegrative == null || minIntegrative < 0) {
      return _fail(ProfileFormError.minimums);
    }
    cassa = (
      fundName: f.fundName.trim(),
      subjectiveRate: subjectiveRate,
      integrativeRate: integrativeRate,
      minSubjective: minSubjective,
      minIntegrative: minIntegrative,
    );
  }

  var fundYear = 0;
  final enrolled = f.fundYear.trim();
  if (fundType == 'inarcassa' && (f.under35 || enrolled.isNotEmpty)) {
    fundYear = RegExp(r'^\d{4}$').hasMatch(enrolled) ? int.parse(enrolled) : 0;
    if (fundYear < _firstYear || fundYear > now.toLocal().year) return _fail(ProfileFormError.fundYear);
  }

  // toSet() keeps insertion order: the duplicates go, the order stays.
  final incomeCategories = f.incomeCategories.map((c) => c.trim()).where((c) => c.isNotEmpty).toSet().toList();
  if (incomeCategories.isEmpty) return _fail(ProfileFormError.incomeCategories);

  return (
    profile: PivaProfileInput(
      atecoCode: atecoCode,
      coefficient: coefficient,
      startYear: startYear,
      startupRate: f.startupRate,
      fundType: fundType,
      fundName: cassa.fundName,
      subjectiveRate: cassa.subjectiveRate,
      integrativeRate: cassa.integrativeRate,
      minSubjective: cassa.minSubjective,
      minIntegrative: cassa.minIntegrative,
      inpsReduction: f.inpsReduction && (fundType == 'artigiani' || fundType == 'commercianti'),
      incomeCategories: incomeCategories,
      declaredIncome: Map.of(f.declaredIncome),
      fundYear: fundYear,
      under35: fundType == 'inarcassa' && f.under35,
    ),
    error: null,
  );
}

/// The `declaredIncome` map to save for the previous-year amount field: the
/// [stored] map (the profile as it is at submit time — a write replaces the whole
/// object) with [year] set to what was typed, every other key carried through.
/// Emptied, a declared number becomes `null` ("derive it from the ledger"); an
/// unanswered year stays unanswered. A negative or unreadable amount is the one
/// error: `invalid` is set and the map is null. Never mutates [stored], and the
/// saved value is always a `double`.
({Map<String, double?>? declaredIncome, bool invalid}) declaredFromForm(
  Map<String, double?> stored,
  int year,
  String text,
) {
  final key = '$year';
  final out = Map<String, double?>.of(stored);
  if (text.trim().isEmpty) {
    if (out[key] != null) out[key] = null;
    return (declaredIncome: out, invalid: false);
  }
  final v = parseAmount(text);
  if (v == null || v < 0) return (declaredIncome: null, invalid: true);
  // '-0' reads as -0.0: adding 0.0 turns it into 0.0, as in `_optionalAmount`.
  out[key] = v + 0.0;
  return (declaredIncome: out, invalid: false);
}
