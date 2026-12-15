import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/features/stats/category_details_screen.dart';
import 'package:budgetti/features/stats/stats_screen.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/features/stats/widgets/stats_period_sheet.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

/// Statistiche, state by state of its board (`Statistiche.png`), through what the
/// screen says: its texts, its figures, its lamps, what a touch does. Today is
/// Monday 14 December 2026, the day of the board; every figure is worked out by
/// hand from the rows below (the rules themselves are in stats_rules_test.dart).
void main() {
  setUpAll(loadGeist);

  final today = DateTime(2026, 12, 14, 12);
  final dec = StatsPeriod(year: 2026, month: 12);

  // The Italian euro keeps a no-break space before the sign.
  String nb(String s) => s.replaceAll(' €', ' €');

  var n = 0;
  Transaction tx(
    double amount,
    DateTime date, {
    String category = 'Casa',
    String? type,
    String description = '',
    List<String> tags = const [],
    double othersShare = 0,
    String? reimbursesId,
    String account = 'a',
    String? id,
  }) => Transaction(
    id: id ?? 'tx${n++}',
    accountId: account,
    amount: amount,
    date: date,
    description: description,
    category: category,
    type: type ?? (amount < 0 ? 'expense' : 'income'),
    tags: tags,
    othersShare: othersShare,
    reimbursesId: reimbursesId,
  );

  // December, 2.584 spent by the 14th and 1.870 by the 9th: a groceries trio
  // (870), the rent (1.000), a dinner of 900 of which the others owe 400 (so 500
  // is the owner's), a fare. A salary, a transfer and the 400 that paid the
  // dinner back, none of which is a spend; the reimbursement is not income.
  final december = [
    tx(-100, DateTime(2026, 12, 1), category: 'Spesa', id: 'sp1'),
    tx(-20, DateTime(2026, 12, 1, 18), category: 'Spesa', id: 'sp2'),
    tx(-750, DateTime(2026, 12, 3), category: 'Spesa', id: 'sp3'),
    tx(-1000, DateTime(2026, 12, 9), tags: ['Fissi']),
    tx(
      -900,
      DateTime(2026, 12, 12),
      category: 'Ristoranti',
      description: 'Cena',
      tags: ['Amici'],
      othersShare: 400,
      id: 'cena',
    ),
    tx(
      -214,
      DateTime(2026, 12, 14, 20),
      category: 'Trasporti',
      tags: ['Amici', 'Auto'],
    ),
    tx(3214, DateTime(2026, 12, 2), category: 'Lavoro'),
    tx(500, DateTime(2026, 12, 2), type: 'transfer'),
    tx(400, DateTime(2026, 12, 13), category: 'Lavoro', reimbursesId: 'cena'),
  ];
  // November, to the day: 2.105 by the 9th, 2.936 by the 14th, 3.720 in all.
  final november = [
    tx(-306, DateTime(2026, 11, 1), category: 'Spesa'),
    tx(-1799, DateTime(2026, 11, 9)),
    tx(-831, DateTime(2026, 11, 14), category: 'Ristoranti'),
    tx(-784, DateTime(2026, 11, 30, 23), category: 'Svago'),
  ];
  final rows = [...december, ...november];

  // 3.800 a month in all.
  final budgets = [
    for (final (name, limit) in [
      ('Casa', 1000.0),
      ('Spesa', 800.0),
      ('Ristoranti', 600.0),
      ('Trasporti', 400.0),
      ('Svago', 1000.0),
    ])
      Budget(id: name, userId: 'u', category: name, limit: limit),
  ];

  Future<void> pump(
    WidgetTester tester, {
    List<Transaction>? data,
    StatsPeriod? period,
    DateTime? now,
    Locale locale = const Locale('it'),
    List<Budget>? limits,
    List<Category> categories = const [],
    List<Account> accounts = const [],
    Stream<List<Transaction>> Function()? stream,
    bool settle = true,
    Widget Function(Widget screen)? wrap,
  }) async {
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    final all = data ?? rows;
    final italian = locale.languageCode == 'it';
    final screen = StatsScreen(now: now ?? today);
    await tester.pumpWidget(
      ProviderScope(
        // Riverpod retries a failed read, showing it as loading again meanwhile
        retry: (_, _) => null,
        overrides: [
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(
              name: 'EUR',
              locale: italian ? 'it_IT' : 'en_US',
            ),
          ),
          selectedStatsPeriodProvider.overrideWith(
            () => _Period(period ?? dec),
          ),
          // the database's window and account filter, as the service answers them
          statsRowsProvider.overrideWith(
            (ref, w) =>
                stream?.call() ??
                Stream.value([
                  for (final t in all)
                    if (!t.date.isBefore(w.start) &&
                        !t.date.isAfter(w.end) &&
                        (w.accountId == null || t.accountId == w.accountId))
                      t,
                ]),
          ),
          budgetsProvider.overrideWith(
            (ref) => Stream.value(limits ?? budgets),
          ),
          categoriesProvider.overrideWith((ref) => Stream.value(categories)),
          accountsProvider.overrideWith((ref) => Stream.value(accounts)),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: wrap == null ? screen : wrap(screen),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  Future<void> tapFinder(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tapFinder(tester, find.text(text).first);

  Future<void> tapScope(WidgetTester tester, StatsScope scope) =>
      tapFinder(tester, find.byKey(InstrumentSegments.hitKey(scope)));

  /// What the big figure of the page says, currency included.
  String figure(WidgetTester tester, {Finder? within}) {
    final f = find.byKey(StatsReading.figureKey);
    final one = within == null ? f : find.descendant(of: within, matching: f);
    return tester.widget<Text>(one).textSpan!.toPlainText();
  }

  Finder tile(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(StatTile));

  Finder inTile(String label, String value) =>
      find.descendant(of: tile(label), matching: find.text(value));

  List<Lamp> lamps(WidgetTester tester) =>
      tester.widgetList<Lamp>(find.byType(Lamp)).toList();

  Offset chartAt(WidgetTester tester, int day) {
    final r = tester.getRect(find.byKey(CumulativeChart.chartKey));
    return Offset(r.left + (day - 1) / 30 * r.width, r.center.dy);
  }

  group('a month of expenses (board 1)', () {
    testWidgets('the head, the switches, the figure and what is left', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Statistiche'), findsOneWidget);
      expect(find.text('Tutti i conti'), findsOneWidget);
      for (final s in ['Mese', 'Anno', 'Spese', 'Entrate', 'Tutto']) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      expect(find.byType(MonthRuler), findsOneWidget);
      expect(find.text('Speso a dicembre'), findsOneWidget);
      expect(figure(tester), nb('2.584 €'));
      expect(
        find.text(nb('Restano 1.216 € di budget per 17 giorni.')),
        findsOneWidget,
        reason: '3.800 of budget, 2.584 spent, 17 days to go',
      );
      expect(find.text('Andamento'), findsOneWidget);
      expect(find.text('Cumulato'), findsOneWidget);
    });

    testWidgets(
      'three readouts: 185 a day, 12% under November, 5.722 predicted '
      'with its lamp lit',
      (tester) async {
        await pump(tester);

        expect(inTile('Al giorno', nb('185 €')), findsOneWidget);
        expect(inTile('Su novembre', '−12%'), findsOneWidget);
        expect(inTile('Previsto', nb('5.722 €')), findsOneWidget);
        // the only lamp of the page is the one of Previsto, and it is lit
        expect(lamps(tester).map((l) => l.on), [true]);
        expect(
          find.descendant(of: tile('Previsto'), matching: find.byType(Lamp)),
          findsOneWidget,
        );
      },
    );

    testWidgets('the chart is fed the month, the month before, the budget and '
        'the pace', (tester) async {
      await pump(tester);

      final c = tester.widget<CumulativeChart>(find.byType(CumulativeChart));
      expect(c.days, 31);
      expect(c.current.last, 2584);
      expect(c.current[8], 1870);
      expect(c.previous.last, 3720, reason: 'November, all of it');
      expect(c.budget, 3800);
      expect(c.projection, closeTo(5721.71, 0.01));
      expect(c.projectionLit, isTrue);
      expect(find.text('oggi'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
    });

    testWidgets('a month on budget: the lamp of Previsto is out and the line '
        'says what is left', (tester) async {
      await pump(
        tester,
        limits: [Budget(id: 'b', userId: 'u', category: 'Casa', limit: 6000)],
      );

      expect(lamps(tester).map((l) => l.on), [false]);
      expect(
        find.text(nb('Restano 3.416 € di budget per 17 giorni.')),
        findsOneWidget,
      );
      expect(inTile('Previsto', nb('5.722 €')), findsOneWidget);
    });

    testWidgets('spent beyond the budget already: the line says by how much', (
      tester,
    ) async {
      await pump(
        tester,
        limits: [Budget(id: 'b', userId: 'u', category: 'Casa', limit: 2000)],
      );

      expect(find.text(nb('584 € oltre il budget di 2.000 €')), findsOneWidget);
      expect(lamps(tester).map((l) => l.on), [true]);
    });

    testWidgets('no budget: no line under the figure and a Previsto that '
        'cannot be over anything', (tester) async {
      await pump(tester, limits: const []);

      expect(find.textContaining('budget'), findsNothing);
      expect(lamps(tester).map((l) => l.on), [false]);
      expect(inTile('Previsto', nb('5.722 €')), findsOneWidget);
    });
  });

  group('a finger on the chart (board 2)', () {
    testWidgets('the figure reads the day, the line says what November was '
        'then, the readouts follow and the projection stays', (tester) async {
      await pump(tester);
      final g = await tester.startGesture(chartAt(tester, 9));
      await tester.pump();

      expect(find.text('Speso al 9 dicembre'), findsOneWidget);
      expect(figure(tester), nb('1.870 €'));
      expect(
        find.text(nb('A novembre, alla stessa data, eri a 2.105 €.')),
        findsOneWidget,
      );
      expect(inTile('Al giorno', nb('208 €')), findsOneWidget);
      expect(inTile('Su novembre', '−11%'), findsOneWidget);
      expect(inTile('Previsto', nb('5.722 €')), findsOneWidget);
      expect(
        tester.widget<CumulativeChart>(find.byType(CumulativeChart)).scrub,
        9,
      );
      // the middle of the axis stands under the day now, not under today
      expect(find.text('oggi'), findsNothing);
      expect(find.text('9'), findsOneWidget);

      await g.up();
      await tester.pump();
    });

    testWidgets('lifting the finger gives the page back to today', (
      tester,
    ) async {
      await pump(tester);
      final g = await tester.startGesture(chartAt(tester, 9));
      await tester.pump();
      await g.up();
      await tester.pump();

      expect(find.text('Speso a dicembre'), findsOneWidget);
      expect(figure(tester), nb('2.584 €'));
      expect(
        tester.widget<CumulativeChart>(find.byType(CumulativeChart)).scrub,
        isNull,
      );
      expect(find.text('oggi'), findsOneWidget);
    });

    testWidgets('a swipe upward that starts on the chart scrolls the page and '
        'picks no day', (tester) async {
      await pump(tester);
      double offset() => tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(offset(), 0);

      final g = await tester.startGesture(chartAt(tester, 9));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, -40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump();

      expect(
        offset(),
        greaterThan(100),
        reason: 'the page followed the finger',
      );
      expect(
        tester.widget<CumulativeChart>(find.byType(CumulativeChart)).scrub,
        isNull,
        reason: 'a day is picked by sliding along the line, not by scrolling',
      );
      await g.up();
      await tester.pump();
    });

    testWidgets('sliding along it moves the day; the 11th takes an elided '
        'article', (tester) async {
      await pump(tester);
      final g = await tester.startGesture(chartAt(tester, 9));
      await g.moveTo(chartAt(tester, 11));
      await tester.pump();

      expect(find.text("Speso all'11 dicembre"), findsOneWidget);
      // 1.870 + nothing spent on the 10th and 11th
      expect(figure(tester), nb('1.870 €'));

      await g.up();
      await tester.pump();
    });

    testWidgets('a finger past today stops at today', (tester) async {
      await pump(tester);
      final g = await tester.startGesture(chartAt(tester, 28));
      await tester.pump();

      expect(find.text('Speso al 14 dicembre'), findsOneWidget);
      expect(figure(tester), nb('2.584 €'));

      await g.up();
      await tester.pump();
    });
  });

  group('Al giorno', () {
    testWidgets('the chart turns into one bar a day', (tester) async {
      await pump(tester);
      await tapText(tester, 'Al giorno');

      expect(find.byType(CumulativeChart), findsNothing);
      final b = tester.widget<BarsChart>(find.byType(BarsChart));
      expect(b.values, hasLength(14));
      expect(b.values[0], 120);
      expect(b.values[8], 1000);
      expect(b.highlight, 13);
      expect(b.average, closeTo(2584 / 14, 0.001));
    });
  });

  group('the chart on any day', () {
    testWidgets('the last day of the month: the pace has nowhere left to go '
        'and nothing breaks', (tester) async {
      await pump(tester, now: DateTime(2026, 12, 31, 12));

      expect(tester.takeException(), isNull);
      final c = tester.widget<CumulativeChart>(find.byType(CumulativeChart));
      expect(c.current, hasLength(31));
      expect(c.projection, 2584, reason: 'the pace of a finished month');
    });

    testWidgets('a month shorter than the one before it: the grey line stops '
        'where the month does', (tester) async {
      // October has 31 days, November 30: 40 by the 30th, 100 by the 31st
      final october = [
        tx(-40, DateTime(2026, 10, 15)),
        tx(-60, DateTime(2026, 10, 31)),
      ];
      await pump(
        tester,
        data: [...rows, ...october],
        period: StatsPeriod(year: 2026, month: 11),
      );

      final c = tester.widget<CumulativeChart>(find.byType(CumulativeChart));
      expect(c.days, 30);
      expect(c.previous, hasLength(30));
      expect(c.previous.last, 40);
    });

    testWidgets('Al giorno gives each day of the month its slot, as the axis '
        'under it does', (tester) async {
      await pump(tester);
      await tapText(tester, 'Al giorno');

      final b = tester.widget<BarsChart>(find.byType(BarsChart));
      expect(b.values, hasLength(14), reason: 'up to today');
      expect(b.slots, 31);
    });
  });

  group('where it went (boards 1 and 3)', () {
    final categories = [
      Category(
        id: 'c1',
        userId: 'u',
        name: 'Spesa',
        iconCode: 0,
        colorHex: 0xFFFF0000,
        type: 'expense',
      ),
      Category(
        id: 'c2',
        userId: 'u',
        name: 'Ristoranti',
        iconCode: 0,
        colorHex: 0xFFFF0000,
        type: 'expense',
      ),
    ];

    testWidgets('the categories by share, each with its icon, its percent and '
        'its amount; no colour of the category reaches the screen', (
      tester,
    ) async {
      await pump(tester, categories: categories);

      expect(find.text('Dove sono andati'), findsOneWidget);
      final order = [
        for (final k in ['Casa', 'Spesa', 'Ristoranti', 'Trasporti'])
          tester.getTopLeft(find.byKey(BreakdownList.rowKey(k))).dy,
      ];
      expect(order, [...order]..sort(), reason: '1.000, 870, 500, 214');
      expect(
        find.descendant(
          of: find.byKey(BreakdownList.rowKey('Casa')),
          matching: find.text('39%'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(BreakdownList.rowKey('Spesa')),
          matching: find.text('870'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(BreakdownList.rowKey('Spesa')),
          matching: find.byIcon(Icons.local_grocery_store),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(BreakdownList.rowKey('Ristoranti')),
          matching: find.byIcon(Icons.restaurant),
        ),
        findsOneWidget,
        reason: '500 and 19%: the dinner at the owner\'s share',
      );
      expect(find.text('19%'), findsOneWidget);
      final stored = Colors.red.toARGB32();
      final paint = [
        for (final d in tester.widgetList<DecoratedBox>(
          find.byType(DecoratedBox),
        ))
          if (d.decoration is BoxDecoration)
            (d.decoration as BoxDecoration).color?.toARGB32(),
        for (final i in tester.widgetList<Icon>(find.byType(Icon)))
          i.color?.toARGB32(),
      ];
      expect(paint, isNot(contains(stored)));
    });

    testWidgets('a bar goes orange only beyond its budget: 870 on 800 is, '
        '1.000 on 1.000 is not', (tester) async {
      await pump(tester);

      expect(find.byKey(BreakdownList.overKey('Spesa')), findsOneWidget);
      expect(find.byKey(BreakdownList.overKey('Casa')), findsNothing);
      expect(find.byKey(BreakdownList.overKey('Ristoranti')), findsNothing);
      expect(find.text('budget'), findsOneWidget);
      expect(find.text('oltre il budget'), findsOneWidget);
    });

    testWidgets('no budget, no tick and no key to it', (tester) async {
      await pump(tester, limits: const []);

      expect(find.byKey(BreakdownList.overKey('Spesa')), findsNothing);
      expect(find.text('oltre il budget'), findsNothing);
    });

    testWidgets('Tag: the tags with the tag icon, white bars, the note says '
        'what has none', (tester) async {
      await pump(tester, categories: categories);
      await tapText(tester, 'Tag');

      for (final tag in ['Fissi', 'Amici', 'Auto']) {
        expect(find.byKey(BreakdownList.rowKey(tag)), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byKey(BreakdownList.rowKey('Amici')),
          matching: find.text('28%'),
        ),
        findsOneWidget,
        reason: '500 + 214 of 2.584',
      );
      expect(find.byIcon(Icons.sell_outlined), findsNWidgets(3));
      expect(find.byKey(BreakdownList.rowKey('Casa')), findsNothing);
      expect(
        find.text(
          nb(
            'Le percentuali sono sul totale speso. Una spesa può avere più '
            'tag, o nessuno: 870 € non ne hanno.',
          ),
        ),
        findsOneWidget,
        reason: 'the three groceries rows carry no tag',
      );
      // a tag is not a place
      expect(find.byKey(BreakdownList.overKey('Fissi')), findsNothing);
      await tester.tap(find.byKey(BreakdownList.rowKey('Fissi')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryDetailsScreen), findsNothing);
    });

    testWidgets('a month with nothing tagged says so', (tester) async {
      await pump(tester, data: [tx(-30, DateTime(2026, 12, 3))]);
      await tapText(tester, 'Tag');

      expect(
        find.text('Nessuna spesa con tag in questo periodo.'),
        findsOneWidget,
      );
    });
  });

  group('a category (board 4)', () {
    Future<void> open(
      WidgetTester tester,
      String name, {
      StatsPeriod? period,
      List<Budget>? limits,
      DateTime? now,
      List<Transaction>? data,
    }) async {
      await pump(tester, period: period, limits: limits, now: now, data: data);
      await tapFinder(tester, find.byKey(BreakdownList.rowKey(name)));
    }

    final page = find.byType(CategoryDetailsScreen);
    Finder inPage(Finder f) => find.descendant(of: page, matching: f);

    testWidgets('over its budget: the share of the total, the lamp lit, the '
        'three readouts', (tester) async {
      await open(tester, 'Spesa');

      expect(page, findsOneWidget);
      expect(inPage(find.text('Spesa')), findsOneWidget);
      expect(inPage(find.text('A dicembre, 34% del totale')), findsOneWidget);
      expect(figure(tester, within: page), nb('870 €'));
      expect(
        inPage(find.text(nb('70 € oltre il budget di 800 €'))),
        findsOneWidget,
      );
      expect(
        lamps(tester).where((l) => l.on).length,
        1,
        reason: 'the lamp of the budget line, nothing else',
      );
      // 306 in November and 870 in December: the two months since the first
      expect(inPage(find.text(nb('588 €'))), findsOneWidget);
      expect(inPage(find.text(nb('750 €'))), findsOneWidget);
      expect(inTile('Movimenti', '3'), findsOneWidget);
    });

    testWidgets('twelve months of bars, this one the last and the mean drawn', (
      tester,
    ) async {
      await open(tester, 'Ristoranti');

      expect(inPage(find.text('Ultimi dodici mesi')), findsOneWidget);
      final b = tester.widget<BarsChart>(inPage(find.byType(BarsChart)));
      expect(b.values, hasLength(12));
      expect(b.values.last, 500, reason: 'December, at the owner\'s share');
      expect(b.values[10], 831, reason: 'November');
      expect(b.values.take(10).every((v) => v == 0), isTrue);
      expect(b.highlight, 11);
      expect(
        b.average,
        closeTo((831 + 500) / 2, 0.001),
        reason: 'the months since the first one, not the ten before it',
      );
      expect(b.letters, hasLength(12));
      expect(b.letters!.last, 'D');
    });

    testWidgets('under its budget: the lamp is out; the dinner reads at the '
        'owner\'s share and says so', (tester) async {
      await open(tester, 'Ristoranti');

      expect(inPage(find.text('A dicembre, 19% del totale')), findsOneWidget);
      expect(
        inPage(find.text(nb('100 € sotto il budget di 600 €'))),
        findsOneWidget,
      );
      expect(lamps(tester).where((l) => l.on), isEmpty);
      final row = find.byKey(CategoryKeys.row('cena'));
      expect(
        find.descendant(of: row, matching: find.text('Cena')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('12 dicembre, tua parte')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('−500,00')),
        findsOneWidget,
        reason: '900 raw, 400 owed by the others',
      );
      // 666 on average (831 and 500), 500 the highest, one transaction
      expect(inPage(find.text(nb('666 €'))), findsOneWidget);
    });

    testWidgets('the list is newest first and a plain expense does not claim '
        'a share', (tester) async {
      await open(tester, 'Spesa');

      final first = tester.getTopLeft(find.byKey(CategoryKeys.row('sp3'))).dy;
      final second = tester.getTopLeft(find.byKey(CategoryKeys.row('sp1'))).dy;
      expect(first, lessThan(second), reason: 'the 3rd before the 1st');
      expect(
        find.descendant(
          of: find.byKey(CategoryKeys.row('sp3')),
          matching: find.text('3 dicembre'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('tua parte'), findsNothing);
    });

    testWidgets('an expense paid back in full stays in the list, at nothing, '
        'and counts as a transaction', (tester) async {
      await open(
        tester,
        'Spesa',
        data: [
          ...rows,
          tx(
            -300,
            DateTime(2026, 12, 10),
            category: 'Spesa',
            othersShare: 300,
            id: 'adv',
          ),
        ],
      );

      expect(find.byKey(CategoryKeys.row('adv')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(CategoryKeys.row('adv')),
          matching: find.text('0,00'),
        ),
        findsOneWidget,
        reason: 'no minus sign on a spend that cost the owner nothing',
      );
      expect(inTile('Movimenti', '4'), findsOneWidget);
      expect(figure(tester, within: page), nb('870 €'), reason: 'adds nothing');
    });

    testWidgets('no budget for it: no line, no lamp', (tester) async {
      await open(tester, 'Casa', limits: const []);

      expect(figure(tester, within: page), nb('1.000 €'));
      expect(find.byType(Lamp), findsNothing);
      expect(find.textContaining('budget'), findsNothing);
    });

    testWidgets('opened over the root navigator, so the bottom bar stays '
        'behind it, and the back key comes back', (tester) async {
      await pump(
        tester,
        wrap: (screen) => Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => screen),
        ),
      );
      await tapFinder(tester, find.byKey(BreakdownList.rowKey('Spesa')));

      final root = tester.state<NavigatorState>(find.byType(Navigator).first);
      expect(
        Navigator.of(tester.element(page)),
        same(root),
        reason: 'not the nested navigator of the shell branch',
      );
      await tester.tap(find.widgetWithIcon(RoundKey, Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(page, findsNothing);
      expect(find.text('Statistiche'), findsOneWidget);
    });

    testWidgets('in the year view: its share of the year, no budget', (
      tester,
    ) async {
      await open(
        tester,
        'Casa',
        period: StatsPeriod(year: 2026),
        now: DateTime(2026, 3, 20),
        data: [
          tx(-3000, DateTime(2026, 1, 10)),
          tx(-1000, DateTime(2026, 2, 10), category: 'Spesa'),
        ],
      );

      expect(inPage(find.text('Nel 2026, 75% del totale')), findsOneWidget);
      expect(figure(tester, within: page), nb('3.000 €'));
      expect(find.byType(Lamp), findsNothing);
    });

    testWidgets('a failed read is said on the page too', (tester) async {
      await pump(tester, stream: () => Stream.error(Exception('boom')));
      Navigator.of(tester.element(find.byType(StatsScreen))).push(
        MaterialPageRoute<void>(
          builder: (_) => const CategoryDetailsScreen(category: 'Casa'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(CategoryKeys.error), findsOneWidget);
      expect(find.byKey(StatsReading.figureKey), findsNothing);
    });
  });

  group('income and net', () {
    testWidgets('Entrate: only the salary; the reimbursement is not income, '
        'no lamp, no breakdown', (tester) async {
      await pump(tester);
      await tapScope(tester, StatsScope.income);

      expect(find.text('Entrato a dicembre'), findsOneWidget);
      expect(
        figure(tester),
        nb('3.214 €'),
        reason: '3.614 would count the 400',
      );
      expect(find.byType(Lamp), findsNothing);
      expect(find.text('Dove sono andati'), findsNothing);
      expect(find.textContaining('budget'), findsNothing);
      expect(inTile('Al giorno', nb('230 €')), findsOneWidget);
    });

    testWidgets('Tutto: the net with its sign, what came in and went out, '
        'no lamp', (tester) async {
      await pump(tester);
      await tapScope(tester, StatsScope.all);

      expect(find.text('Netto di dicembre'), findsOneWidget);
      expect(figure(tester), nb('+630 €'));
      expect(find.text(nb('Entrate 3.214, uscite 2.584.')), findsOneWidget);
      expect(find.byType(Lamp), findsNothing);
      // the net's pace: 45 a day over 31 days, with no budget to be over
      expect(inTile('Previsto', nb('1.395 €')), findsOneWidget);
    });

    testWidgets('a month in the red reads in plain ink with a true minus', (
      tester,
    ) async {
      await pump(tester, period: StatsPeriod(year: 2026, month: 11));
      await tapScope(tester, StatsScope.all);

      expect(find.text('Netto di novembre'), findsOneWidget);
      expect(figure(tester), nb('−3.720 €'));
      expect(find.text(nb('Entrate 0, uscite 3.720.')), findsOneWidget);
      expect(find.byType(Lamp), findsNothing);
      expect(inTile('Al giorno', nb('−124 €')), findsOneWidget);
    });
  });

  group('a month that is over', () {
    testWidgets('no pace to project, the budget line says what was left', (
      tester,
    ) async {
      await pump(tester, period: StatsPeriod(year: 2026, month: 11));

      expect(find.text('Speso a novembre'), findsOneWidget);
      expect(figure(tester), nb('3.720 €'));
      expect(find.text(nb('80 € sotto il budget di 3.800 €')), findsOneWidget);
      expect(find.text('Previsto'), findsNothing);
      expect(find.byType(Lamp), findsNothing);
      final c = tester.widget<CumulativeChart>(find.byType(CumulativeChart));
      expect(c.projection, isNull);
      expect(c.current, hasLength(30));
      expect(find.text('oggi'), findsNothing);
      // October holds nothing: a change over nothing is not a percentage
      expect(inTile('Su ottobre', '—'), findsOneWidget);
    });
  });

  group('the year (boards 5 and 6)', () {
    final march = DateTime(2026, 3, 20);
    final year = [
      tx(4000, DateTime(2026, 1, 5), category: 'Lavoro'),
      tx(-3000, DateTime(2026, 1, 10)),
      tx(4000, DateTime(2026, 2, 5), category: 'Lavoro'),
      tx(-4500, DateTime(2026, 2, 10)),
      tx(2000, DateTime(2026, 3, 2), category: 'Lavoro'),
      tx(-2600, DateTime(2026, 3, 5)),
    ];

    Future<void> openYear(WidgetTester tester) async {
      await pump(
        tester,
        data: year,
        now: march,
        period: StatsPeriod(year: 2026),
      );
      await tapScope(tester, StatsScope.all);
    }

    testWidgets('the net of the year, what came in and went out, a ruler of '
        'years', (tester) async {
      await openYear(tester);

      expect(find.text('Netto del 2026'), findsOneWidget);
      expect(figure(tester), nb('−100 €'));
      expect(find.text(nb('Entrate 10.000, uscite 10.100.')), findsOneWidget);
      expect(
        find.textContaining('Messo da parte'),
        findsNothing,
        reason: 'nothing was put aside in a year that ended in the red',
      );
      final r = tester.widget<MonthRuler>(find.byType(MonthRuler));
      expect(r.months.map((m) => m.year), [2022, 2023, 2024, 2025, 2026]);
      expect(find.text('2026'), findsWidgets);
    });

    testWidgets('a year that saved: the percent of what came in', (
      tester,
    ) async {
      await pump(
        tester,
        data: [
          tx(5000, DateTime(2025, 1, 5), category: 'Lavoro'),
          tx(-4000, DateTime(2025, 1, 10)),
        ],
        now: march,
        period: StatsPeriod(year: 2025),
      );
      await tapScope(tester, StatsScope.all);

      expect(figure(tester), nb('+1.000 €'));
      expect(
        find.text(nb('Entrate 5.000, uscite 4.000. Messo da parte il 20%.')),
        findsOneWidget,
      );
    });

    testWidgets('mirrored bars with their key: income above, expenses below, '
        'a dot for a month closed at a loss and not for the open one', (
      tester,
    ) async {
      await openYear(tester);

      expect(find.text('Entrate, sopra'), findsOneWidget);
      expect(find.text('Uscite, sotto'), findsOneWidget);
      expect(find.text('Mese in perdita'), findsOneWidget);
      final c = tester.widget<YearFlowChart>(find.byType(YearFlowChart));
      expect(c.flows.map((f) => f.income), [4000, 4000, 2000]);
      expect(c.flows.map((f) => f.expense), [3000, 4500, 2600]);
      expect(c.lossMonths, [2], reason: 'February only: March is still open');
      expect(find.byKey(YearFlowChart.lossKey(2)), findsOneWidget);
      expect(find.byKey(YearFlowChart.lossKey(3)), findsNothing);
      expect(find.byKey(YearFlowChart.lossKey(1)), findsNothing);
    });

    testWidgets('the table: newest month first, the net bold and signed, the '
        'mean month last', (tester) async {
      await openYear(tester);

      expect(find.text('Mese per mese'), findsOneWidget);
      final tops = [
        for (final m in [3, 2, 1])
          tester.getTopLeft(find.byKey(MonthTable.rowKey(m))).dy,
        tester.getTopLeft(find.byKey(MonthTable.averageKey)).dy,
      ];
      expect(tops, [...tops]..sort());

      Finder cell(Key row, String text) =>
          find.descendant(of: find.byKey(row), matching: find.text(text));
      expect(cell(MonthTable.rowKey(3), 'Marzo'), findsOneWidget);
      expect(cell(MonthTable.rowKey(3), '2.000'), findsOneWidget);
      expect(cell(MonthTable.rowKey(3), '2.600'), findsOneWidget);
      expect(cell(MonthTable.rowKey(3), '−600'), findsOneWidget);
      expect(cell(MonthTable.rowKey(2), '−500'), findsOneWidget);
      expect(cell(MonthTable.rowKey(1), '+1.000'), findsOneWidget);
      final net = tester.widget<Text>(cell(MonthTable.rowKey(2), '−500'));
      expect(net.style!.fontWeight, FontWeight.w700);

      // 10.000, 10.100 and −100 over three months
      expect(cell(MonthTable.averageKey, 'Media'), findsOneWidget);
      expect(cell(MonthTable.averageKey, '3.333'), findsOneWidget);
      expect(cell(MonthTable.averageKey, '3.367'), findsOneWidget);
      expect(cell(MonthTable.averageKey, '−33'), findsOneWidget);
      for (final h in ['Mese', 'Entrate', 'Uscite', 'Netto']) {
        expect(find.text(h), findsWidgets);
      }
    });

    testWidgets('Spese in the year: only the expense side, no loss dot', (
      tester,
    ) async {
      await pump(
        tester,
        data: year,
        now: march,
        period: StatsPeriod(year: 2026),
      );

      expect(find.text('Netto del 2026'), findsNothing);
      expect(find.text('Speso nel 2026'), findsOneWidget);
      expect(figure(tester), nb('10.100 €'));
      expect(find.text('Entrate, sopra'), findsNothing);
      expect(find.text('Uscite, sotto'), findsOneWidget);
      expect(find.byKey(YearFlowChart.lossKey(2)), findsNothing);
      expect(find.text('Dove sono andati'), findsOneWidget);
    });

    testWidgets('Mese and Anno switch the period and keep the scope', (
      tester,
    ) async {
      await pump(
        tester,
        data: year,
        now: march,
        period: StatsPeriod(year: 2026, month: 3),
      );
      expect(find.text('Speso a marzo'), findsOneWidget);

      await tapText(tester, 'Anno');
      expect(find.text('Speso nel 2026'), findsOneWidget);
      expect(find.text('Mese per mese'), findsOneWidget);

      await tapText(tester, 'Mese');
      expect(
        find.text('Speso a marzo'),
        findsOneWidget,
        reason: 'this month again',
      );
    });
  });

  group('an empty period (board 8)', () {
    testWidgets('dashes where the figure goes, what to do, and the scale '
        'stays to leave by', (tester) async {
      await pump(tester, period: StatsPeriod(year: 2025, month: 3));

      expect(find.text('Marzo 2025'), findsOneWidget);
      expect(figure(tester), nb('––,–– €'));
      expect(find.text('Niente a marzo'), findsOneWidget);
      expect(
        find.text(
          'Non ci sono movimenti in questo mese. Scorri la scala qui sopra per '
          'cambiare periodo.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MonthRuler), findsOneWidget);
      expect(find.text('Mese'), findsOneWidget);
      expect(find.byType(TickRuler), findsOneWidget);
      expect(find.byType(CumulativeChart), findsNothing);
      expect(find.byType(Lamp), findsNothing);
      expect(find.text('Dove sono andati'), findsNothing);
    });

    testWidgets('a year with nothing says the year', (tester) async {
      await pump(tester, period: StatsPeriod(year: 2024));

      expect(find.text('Niente nel 2024'), findsOneWidget);
      expect(find.textContaining("movimenti quest'anno"), findsOneWidget);
    });

    testWidgets('only transfers are nothing either', (tester) async {
      await pump(
        tester,
        data: [tx(500, DateTime(2026, 12, 2), type: 'transfer')],
      );

      expect(find.text('Niente a dicembre'), findsOneWidget);
    });
  });

  group('loading and failing', () {
    testWidgets('while the rows come: the label and dashes, no zero', (
      tester,
    ) async {
      await pump(
        tester,
        stream: () => const Stream<List<Transaction>>.empty(),
        settle: false,
      );

      expect(find.byKey(StatsKeys.loading), findsOneWidget);
      expect(figure(tester), nb('––,–– €'));
      expect(find.text('Dicembre'), findsOneWidget);
      expect(find.byType(CumulativeChart), findsNothing);
    });

    testWidgets('a failed read is said by the error card (lamp lit, what is '
        'safe) and the scale stays', (tester) async {
      await pump(tester, stream: () => Stream.error(Exception('boom')));

      expect(find.byKey(StatsKeys.error), findsOneWidget);
      expect(find.text('Qualcosa non è andato'), findsOneWidget);
      expect(find.textContaining("resta dov'è"), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
      expect(find.byType(MonthRuler), findsOneWidget);
    });
  });

  group('the head', () {
    final accounts = [
      Account(
        id: 'a',
        name: 'Conto A',
        balance: 0,
        currency: 'EUR',
        providerName: '',
      ),
      Account(
        id: 'b',
        name: 'Conto B',
        balance: 0,
        currency: 'EUR',
        providerName: '',
      ),
    ];
    final two = [
      tx(-100, DateTime(2026, 12, 5)),
      tx(-50, DateTime(2026, 12, 6), account: 'b'),
    ];

    testWidgets('the account narrows every figure and is named under the '
        'title', (tester) async {
      await pump(tester, data: two, accounts: accounts);
      expect(figure(tester), nb('150 €'));

      await tapFinder(tester, find.byKey(StatsKeys.account));
      await tapText(tester, 'Conto B');

      expect(figure(tester), nb('50 €'));
      expect(find.text('Conto B'), findsOneWidget);
      expect(find.text('Tutti i conti'), findsNothing);
    });

    testWidgets('scrolled, the subtitle says what the page is on instead', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Tutti i conti'), findsOneWidget);

      await tester.drag(find.byType(StatTiles), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(find.text('Dicembre, spese'), findsOneWidget);
      expect(find.text('Tutti i conti'), findsNothing);
    });

    testWidgets('the key of the filter jumps to any year and month at once', (
      tester,
    ) async {
      await pump(tester);

      await tapFinder(tester, find.byKey(StatsKeys.filter));
      expect(find.text('Periodo'), findsOneWidget);
      await tester.tap(find.byKey(StatsPeriodSheet.yearKey(2025)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(StatsPeriodSheet.monthKey(3)));
      await tester.pumpAndSettle();

      expect(find.text('Periodo'), findsNothing, reason: 'a month closes it');
      expect(find.text('Marzo 2025'), findsOneWidget);
      expect(find.text('Niente a marzo'), findsOneWidget);
    });

    testWidgets('the sheet never offers a month or a year that has not come', (
      tester,
    ) async {
      await pump(
        tester,
        now: DateTime(2026, 3, 20),
        period: StatsPeriod(year: 2026, month: 3),
      );
      await tapFinder(tester, find.byKey(StatsKeys.filter));

      expect(find.byKey(StatsPeriodSheet.monthKey(3)), findsOneWidget);
      expect(find.byKey(StatsPeriodSheet.monthKey(4)), findsNothing);
      expect(find.byKey(StatsPeriodSheet.yearKey(2026)), findsOneWidget);
      expect(find.byKey(StatsPeriodSheet.yearKey(2027)), findsNothing);
      // a year behind has all its months
      await tester.tap(find.byKey(StatsPeriodSheet.yearKey(2025)));
      await tester.pumpAndSettle();
      expect(find.byKey(StatsPeriodSheet.monthKey(12)), findsOneWidget);
    });
  });

  group('in English', () {
    const en = Locale('en');

    testWidgets('the same page, worded in English with the euro first', (
      tester,
    ) async {
      await pump(tester, locale: en);

      expect(find.text('Stats'), findsOneWidget);
      expect(find.text('All Accounts'), findsOneWidget);
      for (final s in ['Month', 'Year', 'Expenses', 'Income', 'All']) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      expect(find.text('Spent in December'), findsOneWidget);
      expect(figure(tester), '€2,584');
      expect(find.text('€1,216 of budget left for 17 days.'), findsOneWidget);
      expect(inTile('Per day', '€185'), findsOneWidget);
      expect(inTile('vs November', '−12%'), findsOneWidget);
      expect(inTile('Predicted', '€5,722'), findsOneWidget);
      expect(find.text('Where it went'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('over budget'), findsOneWidget);
      expect(find.textContaining('movement'), findsNothing);
    });

    testWidgets('a finger on the chart and the note under the tags', (
      tester,
    ) async {
      await pump(tester, locale: en);
      final g = await tester.startGesture(chartAt(tester, 9));
      await tester.pump();

      expect(find.text('Spent by 9 December'), findsOneWidget);
      expect(
        find.text('In November, on the same date, you were at €2,105.'),
        findsOneWidget,
      );
      await g.up();
      await tester.pump();

      await tapText(tester, 'Tags');
      expect(
        find.text(
          'Percentages are of the total spent. An expense can have several '
          'tags, or none: €870 of it has none.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the empty month and a month over budget', (tester) async {
      await pump(tester, locale: en, period: StatsPeriod(year: 2025, month: 3));

      expect(find.text('March 2025'), findsOneWidget);
      expect(find.text('Nothing in March'), findsOneWidget);
      expect(
        find.text(
          'There are no transactions this month. Scroll the scale above to '
          'change the period.',
        ),
        findsOneWidget,
      );
    });
  });
}

/// The period the screen opens on, fixed, so a test does not depend on the clock.
class _Period extends SelectedStatsPeriodNotifier {
  _Period(this.start);

  final StatsPeriod start;

  @override
  StatsPeriod build() => start;
}
