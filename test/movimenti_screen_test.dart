import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:budgetti/features/transactions/transactions_screen.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/features/transactions/widgets/movimenti_header.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/period.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

/// Movimenti as its board draws it (Movimenti.png, KitStati.png): the current
/// month with its ruler, the net of the period, the rows by day, search with the
/// match count and the average, the empty month and the loading shape.
/// Made-up data only; today is Monday 14 December 2026.
void main() {
  setUpAll(loadGeist);

  final monday = DateTime(2026, 12, 14, 9);

  Transaction tx(
    String id,
    String description,
    DateTime date,
    double amount, {
    String category = 'Spesa alimentare',
    String account = 'Revolut',
    double othersShare = 0,
    String? reimbursesId,
    String type = 'expense',
  }) => Transaction(
    id: id,
    accountId: account,
    amount: amount,
    date: date,
    description: description,
    category: category,
    type: amount > 0 && type == 'expense' ? 'income' : type,
    othersShare: othersShare,
    reimbursesId: reimbursesId,
  );

  final ledger = [
    tx('e1', 'Esselunga', DateTime(2026, 12, 14, 8), -54.20),
    tx(
      'v1',
      'Vega Carburanti',
      DateTime(2026, 12, 13, 18),
      -60,
      category: 'Auto',
    ),
    tx(
      'g1',
      'Cena da Gino',
      DateTime(2026, 12, 13, 21),
      -129,
      category: 'Ristoranti',
      othersShare: 43,
    ),
    tx(
      'f1',
      'Fattura 41/2026',
      DateTime(2026, 12, 11, 10),
      1830,
      category: 'Lavoro',
      account: 'Widiba',
    ),
    tx('e2', 'Esselunga', DateTime(2026, 12, 9, 17), -83.10),
    tx('n1', 'Conad', DateTime(2026, 11, 20, 12), -30),
  ];

  Account account(String n) =>
      Account(id: n, name: n, balance: 0, currency: 'EUR', providerName: n);

  /// The page query, over the fixture: the same filters the real one applies.
  List<Transaction> shown(Ref ref) {
    final f = ref.watch(transactionFiltersProvider);
    final q = (ref.watch(transactionSearchProvider) ?? '').trim().toLowerCase();
    return [
      for (final t in ledger)
        if ((f.dateRange == null ||
                (!t.date.isBefore(f.dateRange!.start) &&
                    !t.date.isAfter(f.dateRange!.end))) &&
            (f.categories.isEmpty || f.categories.contains(t.category)) &&
            (q.isEmpty || t.description.toLowerCase().contains(q)))
          t,
    ];
  }

  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    String language = 'it',
    Brightness brightness = Brightness.light,
    List<Transaction>? rows,
    bool loading = false,
    List<String> categories = const [],
    double width = 390,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1100);
    addTearDown(tester.view.reset);
    final r = monthRange(monday, monday);
    final app = ProviderScope(
      overrides: [
        transactionFiltersProvider.overrideWith(
          () => _Filters(
            TransactionFilterState(
              dateRange: DateTimeRange(start: r.start, end: r.end),
              categories: categories,
            ),
          ),
        ),
        paginatedTransactionsProvider.overrideWith(
          () =>
              _Page((ref) => loading ? const [] : rows ?? shown(ref), loading),
        ),
        filteredTotalsProvider.overrideWith((ref) {
          final list = loading ? <Transaction>[] : rows ?? shown(ref);
          final view = ownView(list);
          return Stream.value(
            FilteredTotals(
              income: view
                  .where((t) => t.isIncome)
                  .fold(0.0, (s, t) => s + t.amount),
              expense: view
                  .where((t) => t.isExpense)
                  .fold(0.0, (s, t) => s - t.amount),
              count: list.length,
              expenseCount: list.where((t) => t.isExpense).length,
            ),
          );
        }),
        accountsProvider.overrideWith(
          (ref) => Stream.value([account('Revolut'), account('Widiba')]),
        ),
        categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
        receivablesProvider.overrideWithValue(
          const AsyncData({
            'g1': (owed: 43.0, received: 0.0, outstanding: 43.0),
          }),
        ),
        currencyProvider.overrideWithValue(
          NumberFormat.simpleCurrency(locale: language, name: 'EUR'),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        theme: AppTheme.buildTheme(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TransactionsScreen(now: monday),
      ),
    );
    await tester.pumpWidget(app);
    container = ProviderScope.containerOf(
      tester.element(find.byType(TransactionsScreen)),
    );
    // a skeleton shimmers for as long as it is there: it never settles
    if (loading) {
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await tester.pumpAndSettle();
    }
  }

  String nb(String s) => s.replaceAll(' €', ' €');

  DateTimeRange range() =>
      container.read(transactionFiltersProvider).dateRange!;

  group('opens on the current month, in Italian', () {
    testWidgets('title, account, and the ruler ending at December', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Movimenti'), findsOneWidget);
      expect(find.text('Tutti i conti'), findsOneWidget);
      for (final m in ['Ago', 'Set', 'Ott', 'Nov', 'Dic']) {
        expect(find.text(m), findsOneWidget, reason: m);
      }
      expect(
        find.byKey(MonthRuler.tickKey(DateTime(2026, 12))),
        findsOneWidget,
      );
      expect(find.byKey(MonthRuler.tickKey(DateTime(2026, 11))), findsNothing);
    });

    testWidgets('the net of the month, as the totals give it', (tester) async {
      await pump(tester);

      // 1.830 in; out 54,20 + 60 + (129 − 43) + 83,10 = 283,30 own share
      expect(find.text('+'), findsOneWidget);
      expect(find.text('1.546'), findsOneWidget);
      expect(find.text(',70 €'), findsOneWidget);
      expect(
        find.text('Netto di dicembre. Entrate 1.830, uscite 283.'),
        findsOneWidget,
      );
    });

    testWidgets('the rows by day, each day with its net, the rows raw', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Oggi'), findsOneWidget);
      expect(find.text('Ieri'), findsOneWidget);
      expect(find.text('Venerdì 11'), findsOneWidget);
      expect(find.text('Mercoledì 9'), findsOneWidget);
      // the day nets add up the rows under them: today −54,20; yesterday
      // −60 and the −129 dinner (the owner's part of it is only on the row)
      expect(find.text('−54,20'), findsNWidgets(2)); // header and row
      expect(find.text('−189,00'), findsOneWidget);
      expect(find.text('+1.830,00'), findsNWidgets(2));
      // the shared dinner keeps its raw amount and says what is the owner's
      expect(find.text('−129,00'), findsOneWidget);
      expect(find.text('tua parte 86,00'), findsOneWidget);
      expect(find.text(nb('43,00 € da ricevere')), findsOneWidget);
      // category and account under a plain row
      expect(find.text('Spesa alimentare, Revolut'), findsNWidgets(2));
      expect(find.text('Lavoro, Widiba'), findsOneWidget);
    });

    testWidgets('a row from another month is not listed', (tester) async {
      await pump(tester);

      expect(find.text('Conad'), findsNothing);
    });
  });

  group('stepping the ruler', () {
    testWidgets('a tap on Nov shows November; the net says so', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();

      expect(range().start, DateTime(2026, 11, 1));
      expect(range().end, DateTime(2026, 11, 30, 23, 59, 59, 999));
      expect(find.text('Conad'), findsOneWidget);
      expect(find.text('Esselunga'), findsNothing);
      expect(
        find.text('Netto di novembre. Entrate 0, uscite 30.'),
        findsOneWidget,
      );
      expect(
        find.byKey(MonthRuler.tickKey(DateTime(2026, 11))),
        findsOneWidget,
      );
    });

    testWidgets('and back to Dic ends at today, never at the 31st', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dic'));
      await tester.pumpAndSettle();

      expect(range().start, DateTime(2026, 12, 1));
      expect(range().end, DateTime(2026, 12, 14, 23, 59, 59, 999));
    });

    testWidgets('a swipe right goes a month back, left a month forward', (
      tester,
    ) async {
      await pump(tester);

      await tester.fling(find.byType(MonthRuler), const Offset(200, 0), 1000);
      await tester.pumpAndSettle();
      expect(range().start, DateTime(2026, 11, 1));

      await tester.fling(find.byType(MonthRuler), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(range().start, DateTime(2026, 12, 1));

      // already at the present: nothing further
      await tester.fling(find.byType(MonthRuler), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(range().start, DateTime(2026, 12, 1));
      expect(range().end, DateTime(2026, 12, 14, 23, 59, 59, 999));
    });

    testWidgets(
      'an older month keeps its name in view as the ruler walks back',
      (tester) async {
        await pump(tester);

        await tester.tap(find.text('Ago'));
        await tester.pumpAndSettle();

        expect(find.text('Giu'), findsOneWidget);
        expect(find.text('Ago'), findsOneWidget);
        expect(find.text('Dic'), findsNothing);
        expect(range().end, DateTime(2026, 8, 31, 23, 59, 59, 999));
      },
    );
  });

  group('search', () {
    testWidgets('narrows the list and says how many and the average', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(MovimentiHeader.searchKey),
        'esselunga',
      );
      await tester.pumpAndSettle();

      expect(find.text('Esselunga'), findsNWidgets(2));
      expect(find.text('Vega Carburanti'), findsNothing);
      expect(
        find.text(nb('2 movimenti trovati, in media 68,65 € a spesa.')),
        findsOneWidget,
      );
      // −137,30 in all
      expect(find.text('−'), findsOneWidget);
      expect(find.text('137'), findsOneWidget);
    });

    testWidgets('lists by month with the date under the name', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(MovimentiHeader.searchKey),
        'esselunga',
      );
      await tester.pumpAndSettle();

      expect(find.text('Dicembre'), findsOneWidget);
      expect(find.text('Oggi'), findsNothing);
      expect(find.text('Oggi, Revolut'), findsOneWidget);
      expect(find.text('9 dicembre, Revolut'), findsOneWidget);
    });

    testWidgets('a word that matches nothing says so, with no average', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(find.byKey(MovimentiHeader.searchKey), 'zzz');
      await tester.pumpAndSettle();

      expect(find.text('Nessun movimento trovato.'), findsOneWidget);
      expect(find.text('Nessun risultato'), findsOneWidget);
      expect(find.text('Aggiungi un movimento'), findsNothing);
    });

    testWidgets('a shared dinner keeps its date among the results', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await tester.enterText(find.byKey(MovimentiHeader.searchKey), 'cena');
      await tester.pumpAndSettle();

      // no day header over a month-grouped list, so the share line says when
      expect(
        find.bySemanticsLabel(RegExp(r'Ieri.* · .*da ricevere')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('the cross clears it and the month is back', (tester) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(MovimentiHeader.searchKey),
        'esselunga',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(MovimentiHeader.clearKey));
      await tester.pumpAndSettle();

      expect(container.read(transactionSearchProvider), '');
      expect(find.text('Vega Carburanti'), findsOneWidget);
      expect(find.text('Oggi'), findsOneWidget);
      expect(find.byKey(MovimentiHeader.clearKey), findsNothing);
    });
  });

  group('back', () {
    testWidgets('with a search open clears the field as well as the list', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(MovimentiHeader.searchKey),
        'esselunga',
      );
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(container.read(transactionSearchProvider) ?? '', isEmpty);
      expect(
        tester.widget<TextField>(find.byKey(MovimentiHeader.searchKey)).controller!.text,
        isEmpty,
      );
      expect(find.byKey(MovimentiHeader.clearKey), findsNothing);
      expect(find.text('Vega Carburanti'), findsOneWidget);
    });
  });

  group('an empty month and a loading one', () {
    testWidgets('empty: dashes, "Nessun movimento a dicembre", an invitation', (
      tester,
    ) async {
      await pump(tester, rows: const []);

      expect(find.text('Niente in questo periodo'), findsOneWidget);
      expect(
        find.text('Aggiungi un movimento, o allarga il periodo dai filtri.'),
        findsOneWidget,
      );
      expect(find.text('Aggiungi un movimento'), findsOneWidget);
      expect(find.text('Nessun movimento a dicembre.'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      // the ruler stays: the way out of an empty month
      expect(find.text('Nov'), findsOneWidget);
    });

    testWidgets('loading: the shape of the rows, no word of an empty month', (
      tester,
    ) async {
      await pump(tester, loading: true);

      expect(find.byType(Skeleton), findsWidgets);
      expect(find.text('Niente in questo periodo'), findsNothing);
      expect(find.text('Esselunga'), findsNothing);
    });
  });

  group('filters', () {
    testWidgets(
      'a category takes the ruler\'s place as a chip, and lights the key',
      (tester) async {
        await pump(tester, categories: ['Spesa alimentare']);

        expect(find.text('Dicembre'), findsOneWidget);
        expect(find.text('Spesa alimentare'), findsOneWidget);
        expect(find.text('Nov'), findsNothing);
        expect(find.text('Vega Carburanti'), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(MovimentiHeader.filterKey),
            matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('a tap on the chip takes the filter off; the ruler is back', (
      tester,
    ) async {
      await pump(tester, categories: ['Spesa alimentare']);

      await tester.tap(find.text('Spesa alimentare'));
      await tester.pumpAndSettle();

      expect(container.read(transactionFiltersProvider).categories, isEmpty);
      expect(find.text('Nov'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(MovimentiHeader.filterKey),
          matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
        ),
        findsNothing,
      );
    });

    testWidgets('on the plain month the key is calm', (tester) async {
      await pump(tester);

      expect(
        find.descendant(
          of: find.byKey(MovimentiHeader.filterKey),
          matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
        ),
        findsNothing,
      );
    });
  });

  group('selection', () {
    testWidgets('a long press selects a row and the bar counts it', (
      tester,
    ) async {
      await pump(tester);

      await tester.longPress(find.text('Vega Carburanti'));
      await tester.pumpAndSettle();

      expect(find.text('1 SELEZIONATA'), findsOneWidget);
    });
  });

  group('in English', () {
    testWidgets('the same page, with the euro before the figure', (
      tester,
    ) async {
      await pump(tester, language: 'en');

      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text('All Accounts'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Friday 11'), findsOneWidget);
      expect(
        find.text('Net for December. Income 1,830, expenses 283.'),
        findsOneWidget,
      );
      expect(find.text('your share 86.00'), findsOneWidget);
      expect(find.text('€'), findsOneWidget);
      expect(find.text('+'), findsOneWidget);
      expect(find.text('1,546'), findsOneWidget);
    });

    testWidgets('search: the count and the average as the board words them', (
      tester,
    ) async {
      await pump(tester, language: 'en');

      await tester.enterText(
        find.byKey(MovimentiHeader.searchKey),
        'esselunga',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('2 transactions found, €68.65 per expense on average.'),
        findsOneWidget,
      );
    });
  });

  group('dark, at 320 wide', () {
    testWidgets('lays out without overflow', (tester) async {
      await pump(tester, brightness: Brightness.dark, width: 320);

      expect(tester.takeException(), isNull);
      expect(find.text('Cena da Gino'), findsOneWidget);
    });
  });
}

class _Filters extends TransactionFiltersNotifier {
  _Filters(this._initial);

  final TransactionFilterState _initial;

  @override
  TransactionFilterState build() => _initial;
}

/// The page query, as a fixture: its rows follow the filters and the search.
class _Page extends PaginatedTransactionsNotifier {
  _Page(this._rows, this._loading);

  final List<Transaction> Function(Ref ref) _rows;
  final bool _loading;

  @override
  PaginatedTransactionsState build() => PaginatedTransactionsState(
    transactions: _rows(ref),
    isLoading: _loading,
    hasMore: false,
    offset: 0,
  );

  @override
  Future<void> refresh() async {}

  @override
  Future<void> loadMore() async {}
}
