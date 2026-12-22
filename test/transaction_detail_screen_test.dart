import 'dart:async';

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/transactions/edit_transaction_screen.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/features/transactions/widgets/detail_parts.dart';
import 'package:budgetti/features/transactions/widgets/detail_sheets.dart';
import 'package:budgetti/features/transactions/widgets/transaction_page.dart';
import 'package:budgetti/core/detail_rules.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/models/piva.dart'
    show PivaCommitment, PivaDeadline, commitments;
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

/// The ledger the page writes to: every write changes the row it names and the
/// live lists (the share rows, the rows a plan counts) emit again, as the
/// database does.
class _Spy implements FinanceService {
  _Spy(this.ledger, this.changed);

  final Map<String, Transaction> ledger;
  final void Function() changed;
  final updated = <Transaction>[];
  final links = <(String, String?)>[];
  final plans = <(String, String?)>[];
  final taxes = <(String, String?)>[];
  final deleted = <List<String>>[];
  bool fail = false;

  void _maybeFail() {
    if (fail) throw StateError('disk full');
  }

  @override
  Future<void> updateTransaction(Transaction t, {bool followUp = true}) async {
    _maybeFail();
    updated.add(t);
    ledger[t.id] = t;
    changed();
  }

  @override
  Future<void> linkReimbursement(String incomeId, String? expenseId) async {
    _maybeFail();
    links.add((incomeId, expenseId));
    final row = ledger[incomeId];
    if (row != null) {
      ledger[incomeId] = (expenseId ?? '').isEmpty
          ? row.copyWith(clearReimburses: true)
          : row.copyWith(reimbursesId: expenseId);
    }
    changed();
  }

  @override
  Future<void> linkTransactionToCommitment(
    String id,
    String? commitment,
  ) async {
    _maybeFail();
    taxes.add((id, commitment));
    final row = ledger[id];
    if (row != null) {
      ledger[id] = row.copyWith(
        taxCommitmentId: commitment,
        clearTaxCommitment: commitment == null,
      );
    }
    changed();
  }

  @override
  Future<void> linkTransactionToInstallment(
    String transactionId,
    String? installmentId,
  ) async {
    _maybeFail();
    plans.add((transactionId, installmentId));
    final row = ledger[transactionId];
    if (row != null) {
      ledger[transactionId] = installmentId == null
          ? row.copyWith(clearInstallment: true)
          : row.copyWith(installmentId: installmentId);
    }
    changed();
  }

  @override
  Future<void> deleteTransactions(
    List<String> ids, {
    bool followUp = true,
  }) async {
    _maybeFail();
    deleted.add(ids);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The page of a transaction as the Dettaglio board draws it. Made-up data;
/// today is Monday 14 December 2026.
void main() {
  setUpAll(loadGeist);

  final monday = DateTime(2026, 12, 14, 9);

  Account account(String id, String name, double balance) => Account(
    id: id,
    name: name,
    balance: balance,
    currency: 'EUR',
    providerName: '',
  );

  Category category(String name, String type) => Category(
    id: 'cat_$name',
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0x123456,
    type: type,
  );

  Transaction tx(
    String id,
    double amount,
    String description, {
    String type = 'expense',
    String category = 'Auto',
    String accountId = 'w1',
    String? toAccountId,
    DateTime? date,
    double share = 0,
    String? reimburses,
    String? installment,
    List<String> tags = const [],
  }) => Transaction(
    id: id,
    accountId: accountId,
    toAccountId: toAccountId,
    amount: amount,
    date: date ?? DateTime(2026, 12, 13),
    description: description,
    category: category,
    type: type,
    othersShare: share,
    reimbursesId: reimburses,
    installmentId: installment,
    tags: tags,
  );

  final vega = tx('vega', -60, 'Vega Carburanti');
  final concert = tx(
    'concert',
    -215,
    'Biglietti concerto',
    category: 'Svago',
    date: DateTime(2026, 12, 6),
    share: 129,
  );
  // Two have come back: 86 of the 129 the others owe.
  final luca = tx(
    'luca',
    43,
    'Luca',
    type: 'income',
    category: 'Rimborsi',
    accountId: 'w3',
    date: DateTime(2026, 12, 12),
    reimburses: 'concert',
  );
  final sara = tx(
    'sara',
    43,
    'Sara',
    type: 'income',
    category: 'Rimborsi',
    date: DateTime(2026, 12, 13),
    reimburses: 'concert',
  );
  // Free incomes of the last months, which a reimbursement may be linked to.
  final marco = tx(
    'marco',
    43,
    'Marco',
    type: 'income',
    category: 'Lavoro',
    accountId: 'w3',
    date: DateTime(2026, 12, 14),
  );
  final anna = tx(
    'anna',
    20,
    'Anna',
    type: 'income',
    category: 'Lavoro',
    accountId: 'w3',
    date: DateTime(2026, 12, 12),
  );
  final fattura = tx(
    'fattura',
    1830,
    'Fattura 41/2026',
    type: 'income',
    category: 'Lavoro',
    accountId: 'w2',
    date: DateTime(2026, 12, 11),
  );
  final ricarica = tx(
    'ricarica',
    500,
    'Ricarica Revolut',
    type: 'transfer',
    category: 'Transfer',
    accountId: 'w2',
    toAccountId: 'w1',
    date: DateTime(2026, 12, 10),
  );
  // 24 rates of 95,80 from 11 June: seven are due by today.
  final macbook = Installment(
    id: 'p1',
    userId: 'u',
    description: 'MacBook',
    totalAmount: 2299.2,
    installmentCount: 24,
    startDate: DateTime(2026, 6, 11),
  );
  Transaction rata(int n) => tx(
    'rata$n',
    -95.8,
    'Rata MacBook',
    category: 'Tecnologia',
    installment: 'p1',
  );

  late _Spy spy;
  late void Function(List<Transaction>) addToLedger;

  /// The page of [rows] (opening on [index]), reached from a base route so that
  /// leaving it is seen; `/installments` is a stub that says where it went.
  Future<void> pump(
    WidgetTester tester,
    List<Transaction> rows, {
    int index = 0,
    String language = 'it',
    List<Transaction> shared = const [],
    List<Transaction> window = const [],
    List<Installment> plans = const [],
    List<Transaction> planLedger = const [],
    List<Tag> tags = const [],
    List<PivaCommitment> taxes = const [],
    bool sharesLoad = true,
  }) async {
    final ledger = {
      for (final t in [...rows, ...shared, ...planLedger]) t.id: t,
    };
    final shareFeed = StreamController<List<Transaction>>.broadcast();
    final planFeed = StreamController<List<Transaction>>.broadcast();
    addTearDown(shareFeed.close);
    addTearDown(planFeed.close);
    List<Transaction> shareRows() => [
      for (final t in ledger.values)
        if (t.othersShare > 0 || (t.reimbursesId ?? '').isNotEmpty) t,
    ];
    List<Transaction> planRows() => [
      for (final t in ledger.values)
        if (t.installmentId != null || t.isExpense) t,
    ];
    void emit() {
      shareFeed.add(shareRows());
      planFeed.add(planRows());
    }

    addToLedger = (added) {
      for (final t in added) {
        ledger[t.id] = t;
      }
      emit();
    };
    spy = _Spy(ledger, emit);
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TransactionDetailScreen(
                      transactions: rows,
                      initialIndex: index,
                      now: monday,
                    ),
                  ),
                ),
                child: const Text('apri'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/installments',
          builder: (_, _) => const Scaffold(body: Text('i piani a rate')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeServiceProvider.overrideWithValue(spy),
          shareTransactionsProvider.overrideWith(
            (ref) => sharesLoad
                ? (() async* {
                    yield shareRows();
                    yield* shareFeed.stream;
                  })()
                : const Stream<List<Transaction>>.empty(),
          ),
          transactionsProvider(
            null,
          ).overrideWith((ref) => Stream.value(window)),
          installmentsProvider.overrideWith((ref) => Stream.value(plans)),
          installmentTransactionsProvider.overrideWith(
            (ref) => (() async* {
              yield planRows();
              yield* planFeed.stream;
            })(),
          ),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(
              name: 'EUR',
              locale: language == 'it' ? 'it_IT' : 'en_US',
            ),
          ),
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              account('w1', 'Revolut', 2180),
              account('w2', 'Widiba', 9240),
              account('w3', 'PayPal', 220),
            ]),
          ),
          categoriesProvider.overrideWith(
            (ref) => Stream.value([
              category('Auto', 'expense'),
              category('Svago', 'expense'),
              category('Ristoranti', 'expense'),
              category('Lavoro', 'income'),
              category('Rimborsi', 'income'),
            ]),
          ),
          tagsProvider.overrideWith((ref) => Stream.value(tags)),
          pivaDeadlinesProvider.overrideWithValue(taxes),
          pivaTransactionsProvider.overrideWith(
            (ref) => (() async* {
              yield planRows();
              yield* planFeed.stream;
            })(),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  Finder inKey(Key key, String text) =>
      find.descendant(of: find.byKey(key), matching: find.text(text));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  group('a transaction, as the board draws it', () {
    testWidgets('an expense: title, figure, name, day, tiles, no lamp', (
      tester,
    ) async {
      await pump(tester, [vega]);

      expect(find.text('Spesa'), findsOneWidget);
      expect(find.text('−60,00'), findsOneWidget);
      expect(find.text('Vega Carburanti'), findsOneWidget);
      expect(find.text('Domenica 13 dicembre'), findsOneWidget);
      expect(inKey(TransactionPage.categoryKey, 'Auto'), findsOneWidget);
      expect(inKey(TransactionPage.accountKey, 'Revolut'), findsOneWidget);
      expect(inKey(TransactionPage.dateKey, '13 dicembre'), findsOneWidget);
      expect(inKey(TransactionPage.splitKey, 'No'), findsOneWidget);
      expect(find.text('Non è una rata'), findsOneWidget);
      // Nothing here is a decision to make: the display's dot stays out.
      expect(
        tester.widgetList<Lamp>(find.byType(Lamp)).where((l) => l.on),
        isEmpty,
      );
      expect(find.byKey(TransactionPage.shareBarKey), findsNothing);
    });

    testWidgets('an income is signed', (tester) async {
      await pump(tester, [marco]);
      expect(find.text('Entrata'), findsOneWidget);
      expect(find.text('+43,00'), findsOneWidget);
    });
  });

  group('a shared expense (215, the others owe 129, 86 are back)', () {
    final rows = [luca, sara, marco, anna, fattura];

    testWidgets('says what is yours, what is back and what is missing', (
      tester,
    ) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      expect(find.text('Spesa condivisa'), findsOneWidget);
      expect(find.text('−215,00'), findsOneWidget);
      expect(find.text('Tua parte'), findsOneWidget);
      expect(find.text('Ricevuti'), findsOneWidget);
      expect(find.text('Mancano'), findsOneWidget);
      // 86 yours, 86 back, 43 missing: the figures of the legend.
      expect(find.text('86,00'), findsNWidgets(2));
      expect(find.text('43,00'), findsOneWidget);
      expect(inKey(TransactionPage.splitKey, 'In 5, offri 1'), findsOneWidget);
    });

    testWidgets(
      'the bar is as tall as it says, each segment as wide as its cents',
      (tester) async {
        await pump(tester, [concert], shared: [concert, luca, sara]);

        final boxes = find.descendant(
          of: find.byKey(TransactionPage.shareBarKey),
          matching: find.byType(DecoratedBox),
        );
        final sizes = [for (var i = 0; i < 3; i++) tester.getSize(boxes.at(i))];
        // A segment with no child would be laid out at no height at all.
        expect([
          for (final s in sizes) s.height,
        ], everyElement(ShareBar.height));
        // 86 yours, 86 back, 43 missing: two parts, two, one.
        expect(sizes[0].width, closeTo(sizes[1].width, 0.5));
        expect(sizes[1].width / sizes[2].width, closeTo(2, 0.1));
      },
    );

    testWidgets('lists the reimbursements that came back', (tester) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      expect(find.text('Rimborsi'), findsOneWidget);
      expect(find.text('Luca'), findsOneWidget);
      expect(find.text('PayPal, 12 dicembre'), findsOneWidget);
      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('Revolut, 13 dicembre'), findsOneWidget);
      expect(find.text('+43,00'), findsNWidgets(2));
    });

    testWidgets('unlinking one writes at once and can be taken back', (
      tester,
    ) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.unlinkKey('luca')));

      expect(spy.links, [('luca', null)]);
      expect(find.text('Rimborso scollegato'), findsOneWidget);

      await tapText(tester, 'Annulla');
      expect(spy.links, [('luca', null), ('luca', 'concert')]);
    });

    testWidgets('Collega offers the free incomes, the exact one chosen', (
      tester,
    ) async {
      await pump(
        tester,
        [concert],
        shared: [concert, luca, sara],
        window: [luca, sara, ...rows.skip(2)],
      );

      await tap(tester, find.byKey(TransactionPage.linkKey));

      expect(find.text('Collega un rimborso'), findsOneWidget);
      expect(
        find.text(
          'Mancano 43,00\u00A0€. Sono le entrate non ancora collegate.',
        ),
        findsOneWidget,
      );
      // Those that already pay something back are not offered.
      expect(find.byKey(linkSheetRowKey('luca')), findsNothing);
      expect(find.byKey(linkSheetRowKey('marco')), findsOneWidget);
      expect(find.byKey(linkSheetRowKey('anna')), findsOneWidget);
      expect(find.byKey(linkSheetRowKey('fattura')), findsOneWidget);

      await tap(tester, find.byKey(linkSheetButtonKey));

      expect(spy.links, [('marco', 'concert')]);
      expect(find.text('Rimborso collegato'), findsOneWidget);
    });

    testWidgets('Collega links the income that was picked instead', (
      tester,
    ) async {
      await pump(
        tester,
        [concert],
        shared: [concert, luca, sara],
        window: [marco, anna, fattura],
      );

      await tap(tester, find.byKey(TransactionPage.linkKey));
      await tap(tester, find.byKey(linkSheetRowKey('anna')));
      await tap(tester, find.byKey(linkSheetButtonKey));

      expect(spy.links, [('anna', 'concert')]);
    });

    testWidgets('with no income of the right amount nothing is chosen', (
      tester,
    ) async {
      await pump(
        tester,
        [concert],
        shared: [concert, luca, sara],
        window: [anna, fattura],
      );

      await tap(tester, find.byKey(TransactionPage.linkKey));
      await tap(tester, find.byKey(linkSheetButtonKey));

      // The button is not available until the owner picks: no guess is written.
      expect(spy.links, isEmpty);
      expect(find.text('Collega un rimborso'), findsOneWidget);
    });

    testWidgets('Rinuncia al resto shows what changes and writes the share', (
      tester,
    ) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.giveUpKey));

      expect(find.text('Rinunciare al resto?'), findsOneWidget);
      expect(
        find.text(
          '43,00\u00A0€ non tornerà: diventa parte della tua quota di '
          'Biglietti concerto.',
        ),
        findsOneWidget,
      );
      expect(find.text('La tua parte'), findsOneWidget);
      expect(find.text('Diventa'), findsOneWidget);
      expect(find.text('129,00'), findsOneWidget);

      await tapText(tester, 'Rinuncia');

      // The others owe what already came back, and not a cent more.
      expect(spy.updated.single.othersShare, 86);
      expect(spy.updated.single.id, 'concert');
    });

    testWidgets('Annulla gives up nothing', (tester) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.giveUpKey));
      await tapText(tester, 'Annulla');

      expect(spy.updated, isEmpty);
    });

    testWidgets('a reimbursement surplus is a neutral note, not a part', (
      tester,
    ) async {
      final dinner = tx('dinner', -100, 'Cena', share: 40);
      final back = tx(
        'back',
        47,
        'Giulia',
        type: 'income',
        reimburses: 'dinner',
      );
      await pump(tester, [dinner], shared: [dinner, back]);

      expect(find.text('+7,00\u00A0€ di rimborso in eccesso'), findsOneWidget);
      // Nothing is missing any more, and there is nothing left to give up.
      expect(find.text('0,00'), findsOneWidget);
      expect(find.byKey(TransactionPage.giveUpKey), findsNothing);
      // The linked income still reads as a reimbursement, whatever it paid.
      expect(find.text('Giulia'), findsOneWidget);
    });
  });

  group('a reimbursement, seen from the income', () {
    testWidgets('says what it pays back and that it is not income', (
      tester,
    ) async {
      await pump(tester, [luca], shared: [concert, luca, sara]);

      expect(find.text('Entrata'), findsOneWidget);
      expect(find.text('+43,00'), findsOneWidget);
      expect(find.text('Un rimborso non conta come entrata.'), findsOneWidget);
      expect(find.text('Rimborsa'), findsOneWidget);
      expect(
        inKey(TransactionPage.reimbursesKey, 'Biglietti concerto'),
        findsOneWidget,
      );
      expect(
        inKey(
          TransactionPage.reimbursesKey,
          '6 dicembre, ricevuti 86,00 di 129,00',
        ),
        findsOneWidget,
      );
    });

    testWidgets('opens the expense it pays back', (tester) async {
      await pump(tester, [luca], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.reimbursesKey));

      expect(find.text('Spesa condivisa'), findsOneWidget);
      expect(find.text('−215,00'), findsOneWidget);
    });

    testWidgets('a link to an expense that is gone still is not income', (
      tester,
    ) async {
      await pump(tester, [luca], shared: [luca]);

      expect(find.text('Un rimborso non conta come entrata.'), findsOneWidget);
      expect(
        inKey(
          TransactionPage.reimbursesKey,
          "Collegato a una spesa che non c'è",
        ),
        findsOneWidget,
      );
    });

    testWidgets('an income that pays nothing back can be linked here', (
      tester,
    ) async {
      await pump(tester, [marco], shared: [concert, luca, sara]);

      expect(inKey(TransactionPage.reimbursesKey, 'No'), findsOneWidget);
      await tap(tester, find.byKey(TransactionPage.reimbursesKey));
      await tap(tester, find.byKey(ReimbursePanel.rowKey('concert')));

      expect(spy.links, [('marco', 'concert')]);
      expect(find.text('Rimborso collegato'), findsOneWidget);
      // The page follows: the tile now names the expense.
      expect(
        inKey(TransactionPage.reimbursesKey, 'Biglietti concerto'),
        findsOneWidget,
      );
    });
  });

  group('a write from a page never undoes what another page wrote', () {
    testWidgets('a link made on the expense survives the income\'s own save', (
      tester,
    ) async {
      // The pager holds the income as it was opened: unlinked.
      await pump(
        tester,
        [concert, marco],
        shared: [concert, luca, sara],
        window: [marco],
      );
      await tap(tester, find.byKey(TransactionPage.linkKey));
      await tap(tester, find.byKey(linkSheetButtonKey));
      expect(spy.links, [('marco', 'concert')]);

      await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(TransactionPage.categoryKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(CategoryPanel),
          matching: find.text('Rimborsi'),
        ),
      );

      expect(spy.updated.single.id, 'marco');
      expect(spy.updated.single.reimbursesId, 'concert');
    });

    testWidgets('a link taken off in the opened expense stays off', (
      tester,
    ) async {
      await pump(tester, [luca], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.reimbursesKey));
      await tap(tester, find.byKey(TransactionPage.unlinkKey('luca')));
      Navigator.of(tester.element(find.byType(TransactionPage).last)).pop();
      await tester.pumpAndSettle();
      expect(spy.links, [('luca', null)]);

      await tap(tester, find.byKey(TransactionPage.categoryKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(CategoryPanel),
          matching: find.text('Lavoro'),
        ),
      );

      expect(spy.updated.single.reimbursesId, isNull);
    });

    testWidgets('a rata taken off the plan stays off after another change', (
      tester,
    ) async {
      await pump(tester, [rata(99)], plans: [macbook]);
      await tap(tester, find.byKey(TransactionPage.unlinkPlanKey));

      await tap(tester, find.byKey(TransactionPage.categoryKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(CategoryPanel),
          matching: find.text('Svago'),
        ),
      );

      expect(spy.updated.single.installmentId, isNull);
    });

    testWidgets('a share given up in the opened expense is not written back', (
      tester,
    ) async {
      // The pager also holds the expense, as it was when the list was read.
      await pump(tester, [luca, concert], shared: [concert, luca, sara]);
      await tap(tester, find.byKey(TransactionPage.reimbursesKey));
      await tap(tester, find.byKey(TransactionPage.giveUpKey));
      await tapText(tester, 'Rinuncia');
      expect(spy.updated.single.othersShare, 86);
      Navigator.of(tester.element(find.byType(TransactionPage).last)).pop();
      await tester.pumpAndSettle();

      await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(TransactionPage.categoryKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(CategoryPanel),
          matching: find.text('Svago'),
        ),
      );

      expect(spy.updated.last.id, 'concert');
      expect(spy.updated.last.othersShare, 86);
    });
  });

  group('a share typed by hand, and a share that is not known yet', () {
    testWidgets('Fatto on a hand-typed share writes nothing', (tester) async {
      final typed = tx('typed', -100, 'Pizza', share: 37);
      await pump(tester, [typed], shared: [typed]);

      await tap(tester, find.byKey(TransactionPage.splitKey));
      await tap(tester, find.byKey(SplitPanel.doneKey));

      expect(spy.updated, isEmpty);
    });

    testWidgets('a hand-typed share turned on the knob is written', (
      tester,
    ) async {
      final typed = tx('typed', -100, 'Pizza', share: 37);
      await pump(tester, [typed], shared: [typed]);

      await tap(tester, find.byKey(TransactionPage.splitKey));
      await tap(tester, find.byKey(SplitPanel.allKey));
      await tap(tester, find.byKey(SplitPanel.doneKey));

      expect(spy.updated.single.othersShare, 100);
    });

    testWidgets('giving up waits for the reimbursements to be known', (
      tester,
    ) async {
      await pump(
        tester,
        [concert],
        shared: [concert, luca, sara],
        sharesLoad: false,
      );

      await tap(tester, find.byKey(TransactionPage.giveUpKey));

      expect(find.text('Rinunciare al resto?'), findsNothing);
      expect(spy.updated, isEmpty);
    });
  });

  group('a link that points at nothing, or at the wrong expense', () {
    testWidgets('a dangling reimbursement can be taken off', (tester) async {
      await pump(tester, [luca], shared: [luca]);

      await tap(tester, find.byKey(TransactionPage.reimbursesKey));
      await tap(tester, find.byKey(ReimbursePanel.noneKey));

      expect(spy.links, [('luca', null)]);
      expect(inKey(TransactionPage.reimbursesKey, 'No'), findsOneWidget);
    });

    testWidgets('the link disc changes the link of a linked income', (
      tester,
    ) async {
      await pump(tester, [luca], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.changeLinkKey));
      expect(find.byType(ReimbursePanel), findsOneWidget);
      await tap(tester, find.byKey(ReimbursePanel.noneKey));

      expect(spy.links, [('luca', null)]);
    });

    testWidgets('a settled expense says nothing is missing when linking', (
      tester,
    ) async {
      await pump(
        tester,
        [concert],
        shared: [
          concert,
          luca,
          sara,
          tx('mario', 43, 'Mario', type: 'income', reimburses: 'concert'),
        ],
        window: [marco],
      );

      await tap(tester, find.byKey(TransactionPage.linkKey));

      expect(
        find.text('Sono le entrate non ancora collegate.'),
        findsOneWidget,
      );
      // The legend still names the part; the sentence does not say it is owed.
      expect(find.textContaining('Mancano 0'), findsNothing);
    });

    testWidgets('each unlink key names the income it takes off', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, [concert], shared: [concert, luca, sara]);

      expect(find.bySemanticsLabel('Scollega, Luca'), findsOneWidget);
      expect(find.bySemanticsLabel('Scollega, Sara'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a linked income still has its tags', (tester) async {
      await pump(
        tester,
        [luca],
        shared: [concert, luca, sara],
        tags: [Tag(id: 't1', userId: 'u', name: 'cena', colorHex: 0x123456)],
      );

      expect(find.byKey(TransactionPage.tagKey('cena')), findsOneWidget);
    });

    testWidgets('the plan picker rows are plain taps with a whole label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, [vega], plans: [macbook]);

      await tap(tester, find.byKey(TransactionPage.rataKey));

      expect(find.bySemanticsLabel(RegExp(r', $')), findsNothing);
      handle.dispose();
    });
  });

  group('a giroconto', () {
    testWidgets('names both ends with their balance', (tester) async {
      await pump(tester, [ricarica]);

      expect(find.text('Giroconto'), findsOneWidget);
      expect(find.text('500,00'), findsOneWidget);
      expect(find.text('Ricarica Revolut'), findsOneWidget);
      expect(inKey(TransactionPage.accountKey, 'Widiba'), findsOneWidget);
      expect(
        inKey(TransactionPage.accountKey, 'saldo 9.240 €'),
        findsOneWidget,
      );
      expect(inKey(TransactionPage.toAccountKey, 'Revolut'), findsOneWidget);
      expect(
        find.text(
          'Un giroconto tra i tuoi conti: non conta né tra le spese né '
          'tra le entrate.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the swap key turns it round', (tester) async {
      await pump(tester, [ricarica]);

      await tap(tester, find.byKey(TransactionPage.swapKey));

      expect(spy.updated.single.accountId, 'w1');
      expect(spy.updated.single.toAccountId, 'w2');
      expect(inKey(TransactionPage.accountKey, 'Revolut'), findsOneWidget);
    });

    testWidgets('another destination is saved', (tester) async {
      await pump(tester, [ricarica]);

      await tap(tester, find.byKey(TransactionPage.toAccountKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(AccountPanel),
          matching: find.text('PayPal'),
        ),
      );

      expect(spy.updated.single.toAccountId, 'w3');
    });

    testWidgets('the source as destination is refused with a message', (
      tester,
    ) async {
      await pump(tester, [ricarica]);

      await tap(tester, find.byKey(TransactionPage.toAccountKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(AccountPanel),
          matching: find.text('Widiba'),
        ),
      );

      expect(
        find.text('Seleziona un conto di destinazione diverso'),
        findsOneWidget,
      );
      expect(spy.updated, isEmpty);
    });

    testWidgets('a save that fails says so and changes nothing', (
      tester,
    ) async {
      await pump(tester, [ricarica], language: 'en');
      spy.fail = true;

      await tap(tester, find.byKey(TransactionPage.toAccountKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(AccountPanel),
          matching: find.text('PayPal'),
        ),
      );

      expect(
        find.text('Error: Something went wrong. Try again.'),
        findsOneWidget,
      );
      expect(inKey(TransactionPage.toAccountKey, 'Revolut'), findsOneWidget);
    });
  });

  group('the tiles change the value and save at once', () {
    testWidgets('a category of the same kind', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.categoryKey));
      expect(find.text('Lavoro'), findsNothing, reason: 'an income category');
      await tap(
        tester,
        find.descendant(
          of: find.byType(CategoryPanel),
          matching: find.text('Ristoranti'),
        ),
      );

      expect(spy.updated.single.category, 'Ristoranti');
      expect(spy.updated.single.type, 'expense');
      expect(inKey(TransactionPage.categoryKey, 'Ristoranti'), findsOneWidget);
    });

    testWidgets('an account', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.accountKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(AccountPanel),
          matching: find.text('Widiba'),
        ),
      );

      expect(spy.updated.single.accountId, 'w2');
    });

    testWidgets('the day, once Fatto is touched', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.dateKey));
      await tap(tester, find.byKey(DatePanel.todayKey));
      expect(spy.updated, isEmpty, reason: 'the wheel saves on Fatto');
      await tap(tester, find.byKey(DatePanel.doneKey));

      expect(spy.updated.single.date.year, 2026);
      expect(spy.updated.single.date.month, 12);
      expect(spy.updated.single.date.day, 14);
    });

    testWidgets('a split of everything advanced', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.splitKey));
      await tap(tester, find.byKey(SplitPanel.allKey));
      await tap(tester, find.byKey(SplitPanel.doneKey));

      expect(spy.updated.single.othersShare, 60);
      expect(inKey(TransactionPage.splitKey, 'Tutto'), findsOneWidget);
    });

    testWidgets('leaving the split as it was writes nothing', (tester) async {
      await pump(tester, [concert], shared: [concert, luca, sara]);

      await tap(tester, find.byKey(TransactionPage.splitKey));
      await tap(tester, find.byKey(SplitPanel.doneKey));

      expect(spy.updated, isEmpty);
    });

    testWidgets('a tag goes on and comes off', (tester) async {
      await pump(
        tester,
        [vega],
        tags: [
          Tag(id: 't1', userId: 'u', name: 'Amici', colorHex: 0xff0000),
          Tag(id: 't2', userId: 'u', name: 'Lavoro', colorHex: 0x00ff00),
        ],
      );

      await tap(tester, find.byKey(TransactionPage.tagKey('Amici')));
      expect(spy.updated.last.tags, ['Amici']);

      await tap(tester, find.byKey(TransactionPage.tagKey('Lavoro')));
      expect(spy.updated.last.tags, ['Amici', 'Lavoro']);

      await tap(tester, find.byKey(TransactionPage.tagKey('Amici')));
      expect(spy.updated.last.tags, ['Lavoro']);
    });
  });

  group('a tax deadline', () {
    final june = commitments([
      PivaDeadline(
        key: '2026:minimi1_soggettivo',
        kind: 'contributi',
        label: 'Inarcassa · Minimo soggettivo 2026',
        dueDate: DateTime(2026, 6, 30),
        amount: 464.17,
        estimated: true,
        paidDate: null,
        paymentId: null,
        note: '',
      ),
    ], const []);

    testWidgets('an expense is linked to one from its row, and unlinked', (
      tester,
    ) async {
      await pump(tester, [vega], taxes: june);

      await tap(tester, find.byKey(TransactionPage.taxKey));
      await tapText(tester, june.single.label);
      expect(spy.taxes, [('vega', '2026:minimi1')]);
      expect(
        inKey(TransactionPage.taxKey, 'Minimo soggettivo 2026'),
        findsOneWidget,
      );

      await tap(tester, find.byKey(TransactionPage.taxKey));
      await tester.tap(find.text('Nessuna').last);
      await tester.pumpAndSettle();
      expect(spy.taxes.last, ('vega', null));
    });

    testWidgets('without a Partita IVA there is no row', (tester) async {
      await pump(tester, [vega]);
      expect(find.byKey(TransactionPage.taxKey), findsNothing);
    });
  });

  group('a rata', () {
    testWidgets('is attached to a plan from the row', (tester) async {
      await pump(tester, [vega], plans: [macbook]);

      await tap(tester, find.byKey(TransactionPage.rataKey));
      await tapText(tester, 'MacBook');

      expect(spy.plans, [('vega', 'p1')]);
      expect(find.text('Piano MacBook'), findsOneWidget);
      expect(find.text('Non è una rata'), findsNothing);
    });

    testWidgets('shows the plan: schedule against ledger', (tester) async {
      final linked = [for (var i = 0; i < 6; i++) rata(i)];
      final page = rata(99);
      await pump(
        tester,
        [page],
        plans: [macbook],
        planLedger: [...linked, page],
      );

      expect(find.text('Piano MacBook'), findsOneWidget);
      expect(find.text('24 da 95,80\u00A0€'), findsOneWidget);
      expect(
        find.text('7 di 24 pagate, 7 collegate a un movimento.'),
        findsOneWidget,
      );
    });

    testWidgets('draws one tick a rate: linked, hollow, to come', (
      tester,
    ) async {
      final linked = [for (var i = 0; i < 6; i++) rata(i)];
      final page = rata(99);
      await pump(
        tester,
        [page],
        plans: [macbook],
        planLedger: [...linked, page],
      );

      final ticks = tester.widget<RataTicksBar>(find.byType(RataTicksBar));
      expect(ticks.ticks.where((t) => t == RataTick.linked), hasLength(7));
      expect(ticks.ticks.where((t) => t == RataTick.unlinked), isEmpty);
      expect(ticks.ticks.where((t) => t == RataTick.future), hasLength(17));
    });

    testWidgets('the count follows the ledger as rates are linked', (
      tester,
    ) async {
      final page = rata(99);
      await pump(
        tester,
        [page],
        plans: [macbook],
        // Four others and this page's own row: five tied to a movement.
        planLedger: [for (var i = 0; i < 4; i++) rata(i)],
      );
      expect(
        find.text('7 di 24 pagate, 5 collegate a un movimento.'),
        findsOneWidget,
      );
      final hollow = tester
          .widget<RataTicksBar>(find.byType(RataTicksBar))
          .ticks
          .where((t) => t == RataTick.unlinked);
      expect(hollow, hasLength(2), reason: 'paid by the calendar, no movement');

      addToLedger([for (var i = 0; i < 6; i++) rata(i)]);
      await tester.pumpAndSettle();

      expect(
        find.text('7 di 24 pagate, 7 collegate a un movimento.'),
        findsOneWidget,
      );
    });

    testWidgets('Scollega takes it off the plan', (tester) async {
      await pump(tester, [rata(99)], plans: [macbook]);

      await tap(tester, find.byKey(TransactionPage.unlinkPlanKey));

      expect(spy.plans, [('rata99', null)]);
      expect(find.text('Non è una rata'), findsOneWidget);
    });

    testWidgets('Apri il piano goes to the plans', (tester) async {
      await pump(tester, [rata(99)], plans: [macbook]);

      await tap(tester, find.byKey(TransactionPage.openPlanKey));

      expect(find.text('i piani a rate'), findsOneWidget);
    });

    testWidgets('a plan that is gone reads as no rata', (tester) async {
      await pump(tester, [rata(99)]);

      expect(find.text('Non è una rata'), findsOneWidget);
    });
  });

  group('the pager at the foot', () {
    final a = tx('a', -10, 'Esselunga');
    final b = tx('b', -20, 'Cena da Gino');
    final c = tx('c', -30, 'Netflix');

    testWidgets('says where this one stands and names its neighbours', (
      tester,
    ) async {
      await pump(tester, [a, b, c], index: 1);

      expect(find.text('2 di 3'), findsOneWidget);
      expect(find.text('Esselunga'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('Cena da Gino'), findsOneWidget);
    });

    testWidgets('a swipe turns to the next', (tester) async {
      await pump(tester, [a, b, c], index: 1);

      await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
      await tester.pumpAndSettle();

      expect(find.text('3 di 3'), findsOneWidget);
      expect(find.text('−30,00'), findsOneWidget);
    });

    testWidgets('the keys at the foot turn the page too', (tester) async {
      await pump(tester, [a, b, c]);

      await tap(tester, find.bySemanticsLabel('Pagina successiva'));

      expect(find.text('2 di 3'), findsOneWidget);
    });

    testWidgets('the first has nothing before it', (tester) async {
      await pump(tester, [a, b, c]);

      expect(find.text('1 di 3'), findsOneWidget);
      expect(find.text('Cena da Gino'), findsOneWidget);
    });
  });

  group('delete and edit', () {
    testWidgets('the trash key asks first, then deletes and leaves', (
      tester,
    ) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.deleteKey));
      expect(find.text('Eliminare 1 movimento?'), findsOneWidget);
      expect(
        find.text(
          'Vega Carburanti, −60,00\u00A0€ in tutto. Non si può annullare.',
        ),
        findsOneWidget,
      );
      expect(spy.deleted, isEmpty);

      await tapText(tester, 'Elimina');

      expect(spy.deleted, [
        ['vega'],
      ]);
      expect(find.text('apri'), findsOneWidget, reason: 'left the page');
    });

    testWidgets('Annulla deletes nothing', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.deleteKey));
      await tapText(tester, 'Annulla');

      expect(spy.deleted, isEmpty);
      expect(find.text('Vega Carburanti'), findsOneWidget);
    });

    testWidgets('the display opens Modifica', (tester) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.displayKey));

      expect(find.byType(EditTransactionScreen), findsOneWidget);
    });

    testWidgets('what Modifica saved is on the page when it closes', (
      tester,
    ) async {
      await pump(tester, [vega]);

      await tap(tester, find.byKey(TransactionPage.displayKey));
      await tester.enterText(
        find.descendant(
          of: find.byKey(EditTransactionScreen.noteKey),
          matching: find.byType(TextField),
        ),
        'Q8',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(spy.updated.single.description, 'Q8');
      expect(find.text('Q8'), findsOneWidget);
    });
  });
}
