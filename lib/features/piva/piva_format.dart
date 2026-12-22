import 'package:intl/intl.dart';

/// The only place a non-monetary Partita IVA number (a percentage, a
/// coefficient) becomes text, in its shortest form: `67`, not `67.0`; `26,07`
/// with the Italian separator, no trailing zeros, no thousands separator.
/// #19 and #20 reuse it to put a number back into a field, where `parseAmount`
/// reads the comma and the point alike. Money never comes through here: it goes
/// through `currencyProvider`.
String pivaNumber(num value) => NumberFormat('0.####').format(value);

/// A day as the boards write it: "16 dicembre" / "December 16", with the year
/// "30 giugno 2027" / "June 30, 2027"; Italian writes the first of a month "1°".
String pivaDay(DateTime d, String locale, {bool year = false}) {
  final s = (year ? DateFormat.yMMMMd(locale) : DateFormat.MMMMd(locale)).format(d);
  return locale.startsWith('it') && d.day == 1 ? s.replaceFirst('1 ', '1° ') : s;
}

/// "Mercoledì 16 dicembre" / "Wednesday, December 16".
String pivaWeekdayDay(DateTime d, String locale) =>
    toBeginningOfSentenceCase(DateFormat.MMMMEEEEd(locale).format(d), locale);

/// A label as the lists show it: the no-break space before each ` · ` keeps the
/// dot on the line of the word it follows, where a plain wrap would leave it
/// dangling at the start of the next one, and one before a closing year keeps
/// "Saldo 2026" together instead of leaving "2026" alone. Display only — never
/// saved, never compared.
String pivaNoBreak(String s) => s
    .replaceAll(' · ', '\u00A0· ')
    .replaceFirstMapped(RegExp(r' ((?:19|20)\d{2})$'), (m) => '\u00A0${m[1]}');

// The fiscal terms. Identical in both languages (decision of the parent issue),
// so Dart constants and not ARB keys: a key translated twice the same is one
// more place to get it wrong. Same words as the web (`PivaForecast.tsx`,
// `PivaProfileForm.tsx`).
const pivaCompensi = 'Compensi';

/// The regime, as the settings root says it of a profile that is set up.
const pivaForfettario = 'Forfettario';
const pivaGrossIncome = 'reddito lordo';
const pivaTaxable = 'Imponibile';
const pivaFlatTax = 'Imposta sostitutiva';
const pivaTaxLine = 'imposta';

/// The line of the receipt that takes the contributions of the year off.
String pivaContributionsPaidIn(int year) => 'Contributi versati nel $year';
const pivaContributions = 'Contributi';

/// The name of the `imposta` kind on a deadline, as [pivaContributions] is the
/// `contributi` one.
const pivaTaxKind = 'Imposta';

// The fields of the profile, as the board names its tiles: the same words in both
// languages.
const pivaCoefficient = 'Coefficiente';
const pivaSubjective = 'Soggettivo';
const pivaIntegrative = 'Integrativo';
const pivaMinSubjective = 'Minimo soggettivo';
const pivaMinIntegrative = 'Minimo integrativo';
const pivaInpsReduction = 'Riduzione contributiva 35%';

/// `fundType` → the name of the fund. A `fundType` that is not here has no name.
const pivaFundLabels = {
  'gestione_separata': 'Gestione Separata INPS',
  'artigiani': 'Artigiani INPS',
  'commercianti': 'Commercianti INPS',
  'inarcassa': 'Inarcassa',
  'cassa': 'Cassa professionale',
};

/// `fundType` → its short name, the one on the profile's four-way choice.
const pivaFundShort = {
  'gestione_separata': 'Gestione Separata',
  'artigiani': 'Artigiani',
  'commercianti': 'Commercianti',
  'inarcassa': 'Inarcassa',
  'cassa': 'Cassa professionale',
};
