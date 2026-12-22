import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/dashboard/widgets/home_body.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

/// The Home as the board draws it (Home.png): the balance, this month's budget
/// against its pace, four keys with their lamps, and "In arrivo". Made-up data
/// only; today is Monday 14 December 2026, accounts total 12.480,32 €.
void main() {
  setUpAll(loadGeist);

  final monday = DateTime(2026, 12, 14, 9);

  Account account(String n) =>
      Account(id: n, name: n, balance: 0, currency: 'EUR', providerName: n);

  PivaDeadline deadline(
    String label,
    DateTime due, {
    double amount = 1240,
    bool estimated = false,
  }) => PivaDeadline(
    key: '2026:$label',
    kind: 'contributi',
    label: label,
    dueDate: due,
    amount: amount,
    estimated: estimated,
    paidDate: null,
    paymentId: null,
    note: '',
  );

  Installment plan(String name, DateTime first, int rates, double total) =>
      Installment(
        id: name,
        userId: 'u',
        description: name,
        totalAmount: total,
        installmentCount: rates,
        startDate: first,
      );

  // rata 10 of 12 on 15 Dec; rata 8 of 24 on 11 Jan
  final divano = plan('Divano', DateTime(2026, 3, 15), 12, 1080);
  final macbook = plan('MacBook', DateTime(2026, 6, 11), 24, 2299.2);

  final busy = _Data(
    balance: 12480.32,
    spent: 2584,
    limit: 3800,
    drafts: 3,
    deadlines: [deadline('Contributi INPS, saldo', DateTime(2026, 12, 16))],
    plans: [macbook, divano],
    owed: 86,
  );

  late GoRouter router;

  /// Italian puts a no-break space between a figure and its €.
  String nb(String s) => s.replaceAll(' €', '\u00A0€');

  /// Pumps the Home in a router that records where a tap goes.
  Future<List<String>> pump(
    WidgetTester tester,
    _Data d, {
    String language = 'it',
    DateTime? now,
    Brightness brightness = Brightness.light,
    double width = 390,
  }) async {
    // a phone's width, tall enough to see the whole Home
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1100);
    addTearDown(tester.view.reset);
    final opened = <String>[];
    GoRoute stub(String path) => GoRoute(
      path: path,
      builder: (context, state) {
        opened.add(state.uri.toString());
        return const Scaffold(body: Text('elsewhere'));
      },
    );
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              Scaffold(body: HomeBody(now: now ?? monday)),
        ),
        stub('/review-inbox'),
        stub('/piva'),
        stub('/installments'),
        stub('/to-receive'),
        stub('/settings/wallets'),
        stub('/budgets'),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              for (var i = 0; i < d.accounts; i++) account('c$i'),
            ]),
          ),
          dashboardStatsProvider.overrideWithValue(
            AsyncData(
              DashboardStats(
                totalBalance: d.balance,
                monthlyIncome: 0,
                monthlyExpenses: 0,
                netFlow: 0,
                recentTransactions: [
                  Transaction(
                    id: 't',
                    accountId: 'a',
                    amount: -12,
                    date: monday,
                    description: 'Pizzeria Da Gino',
                    category: 'Cibo',
                    type: 'expense',
                  ),
                ],
              ),
            ),
          ),
          budgetsProvider.overrideWith(
            (ref) => Stream.value([
              if (d.limit > 0)
                Budget(id: 'b', userId: 'u', category: 'Cibo', limit: d.limit),
            ]),
          ),
          budgetStatsProvider.overrideWithValue(AsyncData({'Cibo': d.spent})),
          installmentsProvider.overrideWith((ref) => Stream.value(d.plans)),
          pivaDeadlinesProvider.overrideWithValue(
            commitments(d.deadlines, const []),
          ),
          reviewInboxCountProvider.overrideWithValue(d.drafts),
          toReceiveProvider.overrideWithValue(
            AsyncData((total: d.owed, expenses: <Transaction>[])),
          ),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(locale: language, name: 'EUR'),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(language),
          theme: AppTheme.buildTheme(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return opened;
  }

  /// Is the lamp of the key [name] lit?
  bool lampOf(WidgetTester tester, String name) => find
      .descendant(
        of: find.byKey(Key('home-key-$name')),
        matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
      )
      .evaluate()
      .isNotEmpty;

  group('on a busy day, in Italian', () {
    testWidgets('it reads like the board: the balance over 4 accounts', (
      tester,
    ) async {
      await pump(tester, busy);

      expect(find.text('Lunedì 14 dicembre'), findsOneWidget);
      expect(find.text('Saldo su 4 conti'), findsOneWidget);
      expect(find.text('Conti'), findsOneWidget);
      expect(find.text('12.480'), findsOneWidget);
      expect(find.text(',32 €'), findsOneWidget);
    });

    testWidgets('the budget is read against its pace', (tester) async {
      await pump(tester, busy);

      expect(find.text('Budget di dicembre'), findsOneWidget);
      expect(find.text(nb('1.216 € liberi')), findsOneWidget);
      expect(find.text('oggi'), findsOneWidget);
      expect(
        find.text(nb('Spesi 2.584 di 3.800 €, 868 € oltre il ritmo.')),
        findsOneWidget,
      );
    });

    testWidgets('four keys, each with its one line', (tester) async {
      await pump(tester, busy);

      for (final (label, state) in [
        ('Da rivedere', '3 nuovi'),
        ('Partita IVA', 'fra 2 giorni'),
        ('Rate', '2 in corso'),
        ('Da ricevere', nb('86 €')),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(state), findsOneWidget, reason: state);
      }
    });

    testWidgets('the lamp is lit on Da rivedere and Partita IVA only', (
      tester,
    ) async {
      await pump(tester, busy);

      expect(lampOf(tester, 'review'), isTrue);
      expect(lampOf(tester, 'piva'), isTrue);
      expect(lampOf(tester, 'rates'), isFalse);
      expect(lampOf(tester, 'toReceive'), isFalse);
    });

    testWidgets(
      '"In arrivo": rata, deadline, rata, earliest first, with what each is',
      (tester) async {
        await pump(tester, busy);

        expect(find.text('In arrivo'), findsOneWidget);
        final titles = [
          'Rata Divano',
          'Contributi INPS, saldo',
          'Rata MacBook',
        ];
        final tops = [
          for (final t in titles) tester.getTopLeft(find.text(t)).dy,
        ];
        expect(tops, orderedEquals([...tops]..sort()));
        expect(find.text('Rata 10 di 12'), findsOneWidget);
        expect(find.text('Rata 8 di 24'), findsOneWidget);
        expect(find.text('Partita IVA, fra 2 giorni'), findsOneWidget);
        expect(find.text('−90,00'), findsOneWidget);
        expect(find.text('−1.240,00'), findsOneWidget);
        expect(find.text('−95,80'), findsOneWidget);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('dic'), findsNWidgets(2));
        expect(find.text('gen'), findsOneWidget);
      },
    );

    testWidgets(
      'no list of recent transactions, and no receivable in "In arrivo"',
      (tester) async {
        await pump(tester, busy);

        expect(find.text('Pizzeria Da Gino'), findsNothing);
        expect(find.textContaining('Tutto'), findsNothing);
        // the 86 € owed is the key's line, never a row of the panel
        expect(find.text(nb('86 €')), findsOneWidget);
      },
    );

    testWidgets('the panel stops at three rows', (tester) async {
      final more = busy.copyWith(
        deadlines: [
          deadline('Acconto', DateTime(2026, 12, 18)),
          deadline('Saldo', DateTime(2026, 12, 20)),
        ],
      );
      await pump(tester, more);

      expect(
        find.text('Rata MacBook'),
        findsNothing,
        reason: 'the fourth, 11 January',
      );
      expect(find.text('Rata Divano'), findsOneWidget);
      expect(find.text('Acconto'), findsOneWidget);
      expect(find.text('Saldo'), findsOneWidget);
    });
  });

  group('on a calm day', () {
    final calm = _Data(
      balance: 13905.10,
      spent: 412,
      limit: 3800,
      drafts: 0,
      deadlines: [
        deadline('Contributi INPS', DateTime(2027, 2, 16), amount: 1020),
      ],
      plans: [macbook, divano],
      owed: 0,
    );
    final eighth = DateTime(2027, 1, 8, 9);

    testWidgets('no lamp, the keys say nothing, the budget is under its pace', (
      tester,
    ) async {
      await pump(tester, calm, now: eighth);

      expect(find.text('Venerdì 8 gennaio'), findsOneWidget);
      expect(find.text('13.905'), findsOneWidget);
      expect(find.text('Budget di gennaio'), findsOneWidget);
      expect(find.text(nb('3.388 € liberi')), findsOneWidget);
      expect(
        find.text(nb('Spesi 412 di 3.800 €, sotto il ritmo.')),
        findsOneWidget,
      );
      expect(
        find.text('niente'),
        findsNWidgets(2),
        reason: 'Da rivedere, Da ricevere',
      );
      expect(
        find.text('16 febbraio'),
        findsOneWidget,
        reason: 'the key, further than 7 days',
      );
      for (final k in ['review', 'piva', 'rates', 'toReceive']) {
        expect(lampOf(tester, k), isFalse, reason: k);
      }
    });
  });

  group('the states that ask for a decision', () {
    testWidgets('a budget over 100% says by how much, and lights its lamp', (
      tester,
    ) async {
      await pump(tester, busy.copyWith(spent: 4180));

      expect(find.text(nb('380 € oltre il budget')), findsOneWidget);
      expect(find.text(nb('1.216 € liberi')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('home-budget')),
          matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
        ),
        findsOneWidget,
      );
    });

    testWidgets('over the budget, with the lamp beside it, the month is not '
        'cut short for the words on the right', (tester) async {
      await pump(tester, busy.copyWith(spent: 4180));

      final title = tester.renderObject<RenderParagraph>(
        find.text('Budget di dicembre'),
      );
      expect(title.didExceedMaxLines, isFalse);
    });

    testWidgets(
      'an estimated deadline near does not light the key, an overdue official one does',
      (tester) async {
        await pump(
          tester,
          busy.copyWith(
            deadlines: [
              deadline('Acconto', DateTime(2026, 12, 16), estimated: true),
            ],
          ),
        );
        expect(find.text('fra 2 giorni'), findsOneWidget);
        expect(lampOf(tester, 'piva'), isFalse);

        await pump(
          tester,
          busy.copyWith(deadlines: [deadline('Saldo', DateTime(2026, 12, 1))]),
        );
        expect(find.text('scaduta'), findsOneWidget);
        expect(lampOf(tester, 'piva'), isTrue);
      },
    );

    testWidgets('no budget set: one line that opens the budgets', (
      tester,
    ) async {
      final opened = await pump(tester, busy.copyWith(limit: 0));

      expect(find.text('Imposta i budget'), findsOneWidget);
      expect(find.textContaining('oltre il ritmo'), findsNothing);
      await tester.tap(find.text('Imposta i budget'));
      await tester.pumpAndSettle();
      expect(opened, ['/budgets']);
    });
  });

  group('every key and row opens its screen', () {
    testWidgets('the budget block, once a budget is set, opens the budget', (
      tester,
    ) async {
      final opened = await pump(tester, busy);

      expect(find.byKey(const Key('home-budget')), findsOneWidget);
      await tester.tap(find.byKey(const Key('home-budget')));
      await tester.pumpAndSettle();

      expect(opened, ['/budgets']);
    });

    testWidgets('the keys', (tester) async {
      final opened = await pump(tester, busy);

      for (final (name, route) in [
        ('review', '/review-inbox'),
        ('piva', '/piva'),
        ('rates', '/installments'),
        ('toReceive', '/to-receive'),
      ]) {
        await tester.tap(find.byKey(Key('home-key-$name')));
        await tester.pumpAndSettle();
        expect(opened.last, route, reason: name);
        router.pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the accounts link, and the rows of "In arrivo"', (
      tester,
    ) async {
      final opened = await pump(tester, busy);

      for (final (text, route) in [
        ('Conti', '/settings/wallets'),
        ('Rata Divano', '/installments'),
        ('Contributi INPS, saldo', '/piva?section=deadlines'),
        ('Rata MacBook', '/installments'),
      ]) {
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
        expect(opened.last, route, reason: text);
        router.pop();
        await tester.pumpAndSettle();
      }
    });
  });

  group('in English', () {
    testWidgets('the same Home, in the same words as the glossary', (
      tester,
    ) async {
      await pump(tester, busy, language: 'en');

      expect(find.text('Monday 14 December'), findsOneWidget);
      expect(find.text('Balance across 4 accounts'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.text('12,480'), findsOneWidget);
      expect(find.text('.32'), findsOneWidget);
      expect(
        find.text('€'),
        findsOneWidget,
        reason: 'English puts the € before the figure',
      );
      expect(find.text('Divano'), findsOneWidget);
      expect(find.text('December budget'), findsOneWidget);
      expect(find.text('€1,216 left'), findsOneWidget);
      expect(
        find.text('Spent 2,584 of €3,800, €868 ahead of pace.'),
        findsOneWidget,
      );
      for (final t in [
        'To review',
        '3 new',
        'in 2 days',
        'Installments',
        '2 running',
        'To receive',
        'Coming up',
        'Installment 10 of 12',
      ]) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      expect(find.text('−1,240.00'), findsOneWidget);
    });
  });

  testWidgets(
    'dark: the dark ink on the figure and the dark sheet under "In arrivo"',
    (tester) async {
      await pump(tester, busy, brightness: Brightness.dark);

      final dark = StrumentoTokens.dark;
      expect(tester.widget<Text>(find.text('12.480')).style!.color, dark.ink);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == dark.sheet,
        ),
        findsOneWidget,
      );
      expect(lampOf(tester, 'review'), isTrue);
      expect(lampOf(tester, 'rates'), isFalse);
    },
  );

  group('the edges', () {
    testWidgets('the right-hand texts sit flush against the margin', (
      tester,
    ) async {
      await pump(tester, busy);

      // 390 wide, 26 of margin
      expect(tester.getTopRight(find.text(nb('1.216 € liberi'))).dx, 364);
      expect(tester.getTopRight(find.text('budgetti')).dx, 364);
    });

    testWidgets('a lit key says its state in ink, a calm one in grey', (
      tester,
    ) async {
      await pump(tester, busy);

      final t = StrumentoTokens.light;
      Color? stateColour(String s) =>
          tester.widget<Text>(find.text(s)).style!.color;
      expect(stateColour('3 nuovi'), t.ink);
      expect(stateColour('fra 2 giorni'), t.ink);
      expect(stateColour('2 in corso'), t.soft);
      expect(stateColour(nb('86 €')), t.soft);
    });

    testWidgets(
      'a deadline of 0 € ("acconto non dovuto") is nowhere on the Home',
      (tester) async {
        await pump(
          tester,
          busy.copyWith(
            deadlines: [
              deadline('Non dovuto', DateTime(2026, 12, 16), amount: 0),
            ],
          ),
        );

        expect(find.text('Non dovuto'), findsNothing);
        expect(find.text('−0,00'), findsNothing);
        expect(lampOf(tester, 'piva'), isFalse);
        expect(
          find.text('niente'),
          findsOneWidget,
          reason: 'the Partita IVA key',
        );
      },
    );

    testWidgets(
      'a narrow phone and the longest month and wording leave no overflow',
      (tester) async {
        await pump(
          tester,
          busy.copyWith(spent: 4180),
          now: DateTime(2026, 9, 14, 9),
          width: 320,
        );

        expect(find.text('Budget di settembre'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'on the first and the last day "oggi" takes the place of the number',
      (tester) async {
        await pump(tester, busy, now: DateTime(2026, 12, 1, 9));
        expect(find.text('oggi'), findsOneWidget);
        expect(find.text('1'), findsNothing);
        expect(find.text('31'), findsOneWidget);

        await pump(tester, busy, now: DateTime(2026, 12, 31, 9));
        expect(find.text('oggi'), findsOneWidget);
        expect(find.text('31'), findsNothing);
        expect(find.text('1'), findsOneWidget);
      },
    );
  });
}

/// What the Home reads, in one place.
class _Data {
  const _Data({
    required this.balance,
    required this.spent,
    required this.limit,
    required this.drafts,
    required this.deadlines,
    required this.plans,
    required this.owed,
    this.accounts = 4,
  });

  final double balance;
  final double spent;
  final double limit;
  final int drafts;
  final List<PivaDeadline> deadlines;
  final List<Installment> plans;
  final double owed;
  final int accounts;

  _Data copyWith({
    double? spent,
    double? limit,
    List<PivaDeadline>? deadlines,
  }) => _Data(
    balance: balance,
    spent: spent ?? this.spent,
    limit: limit ?? this.limit,
    drafts: drafts,
    deadlines: deadlines ?? this.deadlines,
    plans: plans,
    owed: owed,
    accounts: accounts,
  );
}
