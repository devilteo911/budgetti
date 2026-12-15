import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/features/transactions/edit_transaction_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

class _Spy implements FinanceService {
  final updated = <Transaction>[];
  bool fail = false;

  @override
  Future<void> updateTransaction(Transaction t, {bool followUp = true}) async {
    if (fail) throw StateError('disk full');
    updated.add(t);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Modifica: the amount, the note and the kind of a transaction on the keypad of
/// Aggiungi. It must never change what the row is by accident: an income stays
/// positive, a giroconto stays one, a share is never silently clamped.
void main() {
  setUpAll(loadGeist);

  Category category(String name, String type) => Category(
    id: 'cat_$name',
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0x123456,
    type: type,
  );

  Transaction tx({
    double amount = -60,
    String type = 'expense',
    String category = 'Auto',
    double share = 0,
    String? reimburses,
    String? installment,
  }) => Transaction(
    id: 't1',
    accountId: 'w1',
    toAccountId: type == 'transfer' ? 'w2' : null,
    amount: amount,
    date: DateTime(2026, 12, 13),
    description: 'Vega Carburanti',
    category: category,
    type: type,
    othersShare: share,
    reimbursesId: reimburses,
    installmentId: installment,
  );

  late _Spy spy;
  Transaction? popped;
  var closed = false;

  Future<void> open(WidgetTester tester, Transaction t) async {
    spy = _Spy();
    popped = null;
    closed = false;
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeServiceProvider.overrideWithValue(spy),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(name: 'EUR', locale: 'it_IT'),
          ),
          categoriesProvider.overrideWith(
            (ref) => Stream.value([
              category('Auto', 'expense'),
              category('Lavoro', 'income'),
              category('Rimborsi', 'income'),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  popped = await Navigator.of(context).push<Transaction>(
                    MaterialPageRoute(
                      builder: (_) => EditTransactionScreen(transaction: t),
                    ),
                  );
                  closed = true;
                },
                child: const Text('apri'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, String k) async {
    await tester.tap(find.byKey(Keypad.keyOf(k)));
    await tester.pump();
  }

  /// Types [digits] over the amount: empties it first (the amount opens as the
  /// row has it, and a key is added after it).
  Future<void> retype(WidgetTester tester, String digits) async {
    for (var i = 0; i < 8; i++) {
      await key(tester, 'back');
    }
    for (final c in digits.split('')) {
      await key(tester, c == ',' ? '.' : c);
    }
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the row\'s own values, amount unsigned', (
    tester,
  ) async {
    await open(tester, tx(amount: -208.8));

    expect(find.text('Modifica'), findsOneWidget);
    expect(find.text('208,80'), findsOneWidget);
    expect(find.text('Importo'), findsOneWidget);
    expect(find.text('Vega Carburanti'), findsOneWidget);
  });

  testWidgets('an expense stays an expense; the note is trimmed', (
    tester,
  ) async {
    await open(tester, tx());
    await retype(tester, '12,5');
    await tester.enterText(
      find.descendant(
        of: find.byKey(EditTransactionScreen.noteKey),
        matching: find.byType(TextField),
      ),
      '  PayPal, 3 rate ',
    );
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await save(tester);

    final t = spy.updated.single;
    expect(t.amount, -12.5);
    expect(t.description, 'PayPal, 3 rate');
    expect([t.type, t.category, t.accountId], ['expense', 'Auto', 'w1']);
    expect(popped, same(t), reason: 'the page is handed the saved row');
  });

  testWidgets('an income stays positive', (tester) async {
    await open(tester, tx(amount: 100, type: 'income', category: 'Lavoro'));
    await retype(tester, '250');
    await save(tester);

    expect(spy.updated.single.amount, 250);
    expect(spy.updated.single.type, 'income');
  });

  testWidgets('a giroconto stays one and offers no other kind', (tester) async {
    await open(tester, tx(amount: 40, type: 'transfer', category: 'Transfer'));

    expect(find.text('Spesa'), findsNothing);
    expect(find.text('Entrata'), findsNothing);

    await retype(tester, '55');
    await save(tester);

    expect(spy.updated.single.amount, 55);
    expect(spy.updated.single.type, 'transfer');
    expect(spy.updated.single.toAccountId, 'w2');
  });

  group('the kind', () {
    testWidgets('a shared expense keeps its kind: no switch, no lost split', (
      tester,
    ) async {
      await open(tester, tx(amount: -100, share: 75));

      expect(find.text('Spesa'), findsNothing);
      expect(find.text('Entrata'), findsNothing);
      await retype(tester, '120');
      await save(tester);

      expect(spy.updated.single.type, 'expense');
      expect(spy.updated.single.othersShare, 75);
    });

    testWidgets('a reimbursement keeps its kind: no switch, no lost link', (
      tester,
    ) async {
      await open(
        tester,
        tx(amount: 43, type: 'income', category: 'Rimborsi', reimburses: 'e1'),
      );

      expect(find.text('Spesa'), findsNothing);
      expect(find.text('Entrata'), findsNothing);
      await retype(tester, '40');
      await save(tester);

      expect(spy.updated.single.reimbursesId, 'e1');
    });

    testWidgets('a rata does not follow the row into an income', (
      tester,
    ) async {
      await open(tester, tx(installment: 'p1'));
      await tester.tap(find.text('Entrata'));
      await tester.pump();
      await save(tester);

      expect(spy.updated.single.type, 'income');
      expect(spy.updated.single.installmentId, isNull);
    });

    testWidgets('an expense that stays one keeps its rata', (tester) async {
      await open(tester, tx(installment: 'p1'));
      await retype(tester, '70');
      await save(tester);

      expect(spy.updated.single.installmentId, 'p1');
    });

    testWidgets('an expense turned into an income is positive, in an income '
        'category', (tester) async {
      await open(tester, tx());
      await tester.tap(find.text('Entrata'));
      await tester.pump();
      await save(tester);

      final t = spy.updated.single;
      expect(t.amount, 60);
      expect(t.type, 'income');
      expect(t.category, 'Lavoro');
    });

    testWidgets('an income turned into an expense is negative', (tester) async {
      await open(tester, tx(amount: 43, type: 'income', category: 'Rimborsi'));
      await tester.tap(find.text('Spesa'));
      await tester.pump();
      await save(tester);

      final t = spy.updated.single;
      expect(t.amount, -43);
      expect(t.type, 'expense');
      expect(t.category, 'Auto');
    });

    testWidgets('the display shows an income with its plus', (tester) async {
      await open(tester, tx());
      await tester.tap(find.text('Entrata'));
      await tester.pump();

      expect(find.text('+60,00'), findsOneWidget);
    });
  });

  group('a shared expense (100, the others owe 75)', () {
    final tooMuch = lookupAppLocalizations(const Locale('it')).txShareTooMuch;

    testWidgets('lowered to 90 it keeps what the others owe', (tester) async {
      await open(tester, tx(amount: -100, share: 75));
      await retype(tester, '90');
      await save(tester);

      expect(spy.updated.single.amount, -90);
      expect(spy.updated.single.othersShare, 75);
    });

    testWidgets('lowered to 50 it is refused, on the display', (tester) async {
      await open(tester, tx(amount: -100, share: 75));
      await retype(tester, '50');
      await save(tester);

      expect(find.text(tooMuch), findsOneWidget);
      expect(spy.updated, isEmpty);
      expect(closed, isFalse);

      // The next key takes the message back.
      await key(tester, '1');
      expect(find.text(tooMuch), findsNothing);
    });
  });

  group('what is refused', () {
    testWidgets('an empty amount', (tester) async {
      await open(tester, tx());
      await retype(tester, '');
      await save(tester);

      expect(find.text("Inserisci l'importo"), findsOneWidget);
      expect(spy.updated, isEmpty);
    });

    testWidgets('a blank note', (tester) async {
      await open(tester, tx());
      await tester.enterText(
        find.descendant(
          of: find.byKey(EditTransactionScreen.noteKey),
          matching: find.byType(TextField),
        ),
        '   ',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await save(tester);

      expect(spy.updated, isEmpty);
      expect(closed, isFalse);
      expect(find.text('Modifica'), findsOneWidget);
    });

    testWidgets('a save that fails says so and stays open', (tester) async {
      await open(tester, tx());
      spy.fail = true;
      await save(tester);

      expect(find.textContaining('Errore'), findsOneWidget);
      expect(closed, isFalse);
    });
  });
}
