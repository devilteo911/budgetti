import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/services/pending_transaction_service.dart'
    show draftForeignAmount;
import 'package:budgetti/core/services/bank_draft.dart'
    show withoutForeignAmount;

/// What the review inbox decides before it draws anything. Pure: the screen only
/// draws what these say.

/// What a draft still needs from the owner before it can be booked. [none] is
/// the draft one touch books; every other kind lights the lamp.
enum DraftNeed { none, duplicate, foreign, kind, unreadable }

/// The need of [d], the first of: a message the parser could not read (it is
/// written by hand), a flag against a movement already in the account, a figure in
/// another currency, an undecided direction. One at a time, in that order: a
/// flagged foreign draft is asked about its twin first, the euros after.
DraftNeed draftNeed(PendingTransaction d) {
  if (d.status == 'skipped') return DraftNeed.unreadable;
  if (d.duplicateOfId != null) return DraftNeed.duplicate;
  if (draftForeignAmount(d) != null) return DraftNeed.foreign;
  if (d.suggestedType == 'undecided') return DraftNeed.kind;
  return DraftNeed.none;
}

/// What the card calls a draft: its description, minus the " · 12,50 USD" a
/// foreign push carries (the original figure has a line of its own).
String draftTitle(PendingTransaction d) =>
    withoutForeignAmount(d.parsedDescription);

/// The message a push said, to quote under the figure: the title and the body
/// joined by a dot, the app's own name left out (the label already says it). Null
/// where the snippet is not worth reading: a Widiba draft's is the e-mail
/// greeting, a statement row's (`revcsv_` id) a CSV line, and some have none.
String? rawQuote(PendingTransaction d) {
  if (d.source == 'widiba' ||
      d.gmailMessageId.startsWith('revcsv_') ||
      d.rawSnippet.isEmpty) {
    return null;
  }
  final text = d.rawSnippet.replaceAll(' ⟂ ', ' · ');
  for (final app in const ['Revolut', 'PayPal']) {
    if (text.startsWith('$app · ')) return text.substring(app.length + 3);
  }
  return text;
}

extension DraftNeedLamp on DraftNeed {
  /// The lamp: lit when the owner has a decision to take, dark when one touch
  /// will do.
  bool get lit => this != DraftNeed.none;
}

/// The rows of the table that sets a draft against the movement it may repeat.
enum CompareField { name, date, amount, account }

/// Which of the four rows differ between the draft and the movement already in
/// the account, in the order the table reads. A name differs by its words (case
/// and edge spaces ignored), a date by the calendar day, an amount by the cent and
/// never by its sign (a transfer's credit twin is unsigned), an account by its id,
/// and an account the draft does not know yet always differs.
List<({CompareField field, bool differs})> compareRows({
  required String draftName,
  required DateTime draftDate,
  required double draftAmount,
  required String? draftAccountId,
  required String twinName,
  required DateTime twinDate,
  required double twinAmount,
  required String? twinAccountId,
}) {
  String words(String s) => s.trim().toLowerCase();
  int day(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
  int cents(double v) => (v.abs() * 100).round();
  return [
    (field: CompareField.name, differs: words(draftName) != words(twinName)),
    (field: CompareField.date, differs: day(draftDate) != day(twinDate)),
    (
      field: CompareField.amount,
      differs: cents(draftAmount) != cents(twinAmount),
    ),
    (
      field: CompareField.account,
      differs: draftAccountId == null || draftAccountId != twinAccountId,
    ),
  ];
}

/// How a draft's tick reads at the foot of the screen.
enum TickState {
  /// The draft on the screen: the tall one, in ink.
  current,

  /// The draft on the screen when it asks for a decision: tall and orange.
  currentLamp,

  /// Asks for a decision: orange.
  lamp,

  /// Already looked at: pale.
  seen,

  /// Still to come.
  waiting,
}

/// One tick for each draft. [lamps] says which ask for a decision, [current] the
/// one on the screen (-1 when none is), [seen] the indexes already looked at. The
/// one on the screen is the tall one (orange if it asks something); the lamp
/// beats having been seen: a draft that still asks something does not go pale.
List<TickState> reviewTicks({
  required List<bool> lamps,
  required int current,
  required Set<int> seen,
}) => [
  for (var i = 0; i < lamps.length; i++)
    i == current
        ? (lamps[i] ? TickState.currentLamp : TickState.current)
        : lamps[i]
        ? TickState.lamp
        : seen.contains(i)
        ? TickState.seen
        : TickState.waiting,
];
