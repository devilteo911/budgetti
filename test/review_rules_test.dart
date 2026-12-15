import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/review_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the review inbox decides before it draws anything: what a draft still
/// needs from the owner (the lamp), how two movements are compared, and what the
/// ticks at the foot say.
void main() {
  final day = DateTime(2026, 12, 14, 13, 12);

  PendingTransaction draft({
    String status = 'pending',
    String type = 'expense',
    String description = 'Esselunga',
    String? duplicateOf,
    double amount = -54.2,
  }) => PendingTransaction(
    id: 'd',
    userId: null,
    gmailMessageId: 'g',
    source: 'revolut',
    emailSubject: 'Hai pagato',
    emailReceivedAt: day,
    parsedAmount: amount,
    parsedDescription: description,
    parsedDate: day,
    suggestedType: type,
    suggestedCategory: null,
    counterparty: null,
    rawSnippet: '',
    status: status,
    createdAt: day,
    duplicateOfId: duplicateOf,
    duplicateScore: null,
    duplicateDismissed: false,
  );

  group('what a draft still needs', () {
    test('a plain draft needs nothing: one touch books it', () {
      expect(draftNeed(draft()), DraftNeed.none);
    });

    test('a flagged draft needs the owner to say if it is the same', () {
      expect(draftNeed(draft(duplicateOf: 'tx')), DraftNeed.duplicate);
    });

    test('a foreign figure needs the euro amount', () {
      expect(
        draftNeed(draft(description: 'Steam · 12,50 USD', amount: -12.5)),
        DraftNeed.foreign,
      );
    });

    test('an undecided movement needs expense or transfer', () {
      expect(draftNeed(draft(type: 'undecided')), DraftNeed.kind);
    });

    test('a message that could not be read needs to be written by hand', () {
      expect(draftNeed(draft(status: 'skipped')), DraftNeed.unreadable);
    });

    test('the flag is asked first, then the currency, then the kind', () {
      expect(
        draftNeed(
          draft(
            duplicateOf: 'tx',
            description: 'Steam · 12,50 USD',
            type: 'undecided',
          ),
        ),
        DraftNeed.duplicate,
      );
      expect(
        draftNeed(draft(description: 'Steam · 12,50 USD', type: 'undecided')),
        DraftNeed.foreign,
      );
    });
  });

  group('the draft against what is already in the account', () {
    ({CompareField field, bool differs}) row(
      List<({CompareField field, bool differs})> rows,
      CompareField f,
    ) => rows.singleWhere((r) => r.field == f);

    List<({CompareField field, bool differs})> compare({
      String twinName = 'Vega Carburanti',
      DateTime? twinDate,
      double twinAmount = -60,
      String? twinAccount = 'w1',
    }) => compareRows(
      draftName: 'Vega Carburanti',
      draftDate: DateTime(2026, 12, 13, 18, 30),
      draftAmount: -60,
      draftAccountId: 'w1',
      twinName: twinName,
      twinDate: twinDate ?? DateTime(2026, 12, 13, 9),
      twinAmount: twinAmount,
      twinAccountId: twinAccount,
    );

    test('the same movement differs in nothing, whatever the hour', () {
      expect([for (final r in compare()) r.differs], everyElement(isFalse));
    });

    test('the four rows come in the order the table reads', () {
      expect(
        [for (final r in compare()) r.field],
        [
          CompareField.name,
          CompareField.date,
          CompareField.amount,
          CompareField.account,
        ],
      );
    });

    test('a name differs by its words, not by case or edge spaces', () {
      expect(
        row(compare(twinName: '  vega carburanti '), CompareField.name).differs,
        isFalse,
      );
      expect(
        row(compare(twinName: 'Carburante'), CompareField.name).differs,
        isTrue,
      );
    });

    test('a day differs by the calendar day', () {
      expect(
        row(
          compare(twinDate: DateTime(2026, 12, 12, 23, 59)),
          CompareField.date,
        ).differs,
        isTrue,
      );
    });

    test('an amount differs by the cent, and never by its sign', () {
      expect(
        row(compare(twinAmount: 60), CompareField.amount).differs,
        isFalse,
        reason: 'a credit twin of a transfer is unsigned on the table',
      );
      expect(
        row(compare(twinAmount: -60.01), CompareField.amount).differs,
        isTrue,
      );
    });

    test(
      'an account differs when it is another, or when the draft has none',
      () {
        expect(
          row(compare(twinAccount: 'w2'), CompareField.account).differs,
          isTrue,
        );
        final unknown = compareRows(
          draftName: 'a',
          draftDate: day,
          draftAmount: 1,
          draftAccountId: null,
          twinName: 'a',
          twinDate: day,
          twinAmount: 1,
          twinAccountId: 'w1',
        );
        expect(row(unknown, CompareField.account).differs, isTrue);
      },
    );
  });

  group('how the draft reads on the card', () {
    test('a foreign draft is titled by its merchant, not by its figure', () {
      expect(
        draftTitle(draft(description: 'Steam · 12,50 USD', amount: -12.5)),
        'Steam',
      );
      expect(draftTitle(draft(description: 'Esselunga')), 'Esselunga');
    });

    test('a push is quoted without the app name that opens it', () {
      PendingTransaction push(String snippet, {String source = 'revolut'}) =>
          draft().copyWith(source: source, rawSnippet: snippet);

      expect(
        rawQuote(push('Revolut ⟂ Hai pagato 54,20 € presso Esselunga')),
        'Hai pagato 54,20 € presso Esselunga',
      );
      // A title that carries the amount stays: PayPal puts it there.
      expect(
        rawQuote(
          push('PayPal ⟂ Hai ricevuto 8,50 € EUR ⟂ da Mario', source: 'paypal'),
        ),
        'Hai ricevuto 8,50 € EUR · da Mario',
      );
    });

    test('a Widiba greeting and a statement row are not worth quoting', () {
      expect(
        rawQuote(draft().copyWith(source: 'widiba', rawSnippet: 'Ciao Matteo')),
        isNull,
      );
      expect(
        rawQuote(
          draft().copyWith(
            gmailMessageId: 'revcsv_ab12',
            rawSnippet: '24 giu 2026,Conad,-12,26€',
          ),
        ),
        isNull,
      );
      expect(rawQuote(draft()), isNull, reason: 'nothing was captured');
    });
  });

  group('the ticks at the foot', () {
    test('one a draft: the current one is the tall one', () {
      expect(reviewTicks(lamps: [false, false, true], current: 0, seen: {}), [
        TickState.current,
        TickState.waiting,
        TickState.lamp,
      ]);
    });

    // The board draws the tall tick orange when the draft on the screen asks
    // something: the legend says orange is the lamp, tall is where you are.
    test('the current one is orange when its draft asks something', () {
      expect(reviewTicks(lamps: [true, false], current: 0, seen: {}), [
        TickState.currentLamp,
        TickState.waiting,
      ]);
    });

    test('a draft already looked at is pale, unless it asks for something', () {
      expect(
        reviewTicks(
          lamps: [false, true, false, false],
          current: 3,
          seen: {0, 1},
        ),
        [TickState.seen, TickState.lamp, TickState.waiting, TickState.current],
      );
    });

    test('with nothing left to review every tick is a seen one', () {
      expect(reviewTicks(lamps: [false, false], current: -1, seen: {0, 1}), [
        TickState.seen,
        TickState.seen,
      ]);
    });
  });
}
