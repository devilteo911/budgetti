import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/features/budget/budget_screen.dart';
import 'package:budgetti/features/budget/set_budget_modal.dart';
import 'package:budgetti/features/dashboard/widgets/home_body.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sqlite3/open.dart' as sqlite3open;

import 'fixtures/load_geist.dart';

// See finance_service_seed_test.dart for why the FFI loader is overridden.
void _ensureSqlite() {
  try {
    sqlite3open.open.overrideFor(
      sqlite3open.OperatingSystem.linux,
      () => DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0'),
    );
  } catch (_) {
    // Already overridden or not on Linux — ignore.
  }
}

/// A finance service that records the writes of the sheet instead of making
/// them, and can fail them as a full disk would.
class _Finance extends FinanceService {
  _Finance(super.db, super.userId);

  final saved = <Budget>[];
  final cleared = <String>[];
  Object? failWith;

  @override
  Future<void> upsertBudget(Budget budget) async {
    if (failWith != null) throw failWith!;
    saved.add(budget);
  }

  @override
  Future<void> deleteBudget(
    String category, {
    String period = 'monthly',
  }) async {
    if (failWith != null) throw failWith!;
    cleared.add(category);
  }
}

/// What the screen reads: the limit and what is spent per category.
class _Data {
  const _Data({
    required this.limits,
    required this.spent,
    this.extra = const [],
    this.plans = const [],
  });

  final Map<String, double> limits;
  final Map<String, double> spent;

  /// Expense categories with no limit.
  final List<String> extra;
  final List<Installment> plans;
}

/// *Budget*, *Limite di una categoria* and *Quando si sfora* of `KitRate.png`:
/// what the screen says from the figures, and what a tap asks of the service.
/// The rules are `budget_rules_test.dart`'s. Made-up data only; today is Monday
/// 14 December 2026, the day of the board.
void main() {
  setUpAll(() {
    _ensureSqlite();
    loadGeist();
  });

  final now = DateTime(2026, 12, 14, 9);
  const light = StrumentoTokens.light;

  /// Italian puts a no-break space between a figure and its €.
  String nb(String s) => s.replaceAll(' €', ' €');

  // The light board: 2.584 of 3.800 over nine categories, Ristoranti at 125%.
  const calm = _Data(
    limits: {
      'Ristoranti': 250,
      'Altro': 100,
      'Salute': 150,
      'Bollette': 300,
      'Affitto': 1200,
      'Alimentari': 800,
      'Auto': 500,
      'Svago': 300,
      'Casa': 200,
    },
    spent: {
      'Ristoranti': 312,
      'Altro': 80,
      'Salute': 118,
      'Bollette': 212,
      'Affitto': 744,
      'Alimentari': 496,
      'Auto': 310,
      'Svago': 186,
      'Casa': 126,
    },
  );

  // The board that overflows: 3.952 of 3.800, five rows over or close to it.
  const over = _Data(
    limits: {
      'Ristoranti': 250,
      'Auto': 500,
      'Salute': 150,
      'Alimentari': 700,
      'Vestiti': 150,
      'Affitto': 1000,
      'Bollette': 300,
      'Svago': 400,
      'Casa': 350,
    },
    spent: {
      'Ristoranti': 412,
      'Auto': 640,
      'Salute': 182,
      'Alimentari': 690,
      'Vestiti': 140,
      'Affitto': 922,
      'Bollette': 276,
      'Svago': 368,
      'Casa': 322,
    },
  );

  Category category(String name, {String type = 'expense'}) => Category(
    id: 'c-$name',
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0,
    type: type,
  );

  late AppDatabase db;
  late _Finance finance;

  setUp(() {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
    finance = _Finance(db, 'u');
  });
  tearDown(() async => db.close());

  List<Override> overrides(
    _Data d,
    String language, {
    AsyncValue<Map<String, double>>? stats,

    /// Leave `budgetStatsProvider` to read the ledger of the test.
    bool realStats = false,
  }) => [
    financeServiceProvider.overrideWithValue(finance),
    currencyProvider.overrideWithValue(
      NumberFormat.simpleCurrency(
        name: 'EUR',
        locale: language == 'it' ? 'it_IT' : 'en_US',
      ),
    ),
    categoriesProvider.overrideWith(
      (ref) => Stream.value([
        for (final n in {...d.limits.keys, ...d.extra}) category(n),
        category('Stipendio', type: 'income'),
      ]),
    ),
    budgetsProvider.overrideWith(
      (ref) => Stream.value([
        for (final e in d.limits.entries)
          Budget(
            id: 'b-${e.key}',
            userId: 'u',
            category: e.key,
            limit: e.value,
          ),
      ]),
    ),
    if (!realStats)
      budgetStatsProvider.overrideWithValue(stats ?? AsyncData(d.spent)),
    installmentsProvider.overrideWith((ref) => Stream.value(d.plans)),
  ];

  /// The screen in [language], in a router that records where a tap goes.
  Future<List<String>> pump(
    WidgetTester tester,
    _Data d, {
    String language = 'it',
    Brightness brightness = Brightness.light,
    DateTime? today,
    AsyncValue<Map<String, double>>? stats,
    // false while the screen waits: its skeleton shimmers for ever
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => BudgetScreen(now: today ?? now),
        ),
        GoRoute(
          path: '/installments',
          builder: (context, state) {
            opened.add(state.uri.toString());
            return const Scaffold(body: Text('elsewhere'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides(d, language, stats: stats),
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.buildTheme(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return opened;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder inFace(String text) => find.descendant(
    of: find.byKey(InstrumentDisplay.faceKey),
    matching: find.text(text),
  );

  bool lampLit(WidgetTester tester) => find
      .descendant(
        of: find.byKey(InstrumentDisplay.faceKey),
        matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
      )
      .evaluate()
      .isNotEmpty;

  /// The names of the tracked rows, top to bottom.
  List<String> rowNames(WidgetTester tester) {
    final rows = [
      for (final e
          in find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey &&
                    (w.key! as ValueKey).value.toString().startsWith(
                      'budget-row-',
                    ),
              )
              .evaluate())
        e.widget,
    ];
    rows.sort(
      (a, b) => tester
          .getTopLeft(find.byWidget(a))
          .dy
          .compareTo(tester.getTopLeft(find.byWidget(b)).dy),
    );
    return [
      for (final r in rows)
        (r.key! as ValueKey).value.toString().substring('budget-row-'.length),
    ];
  }

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  group('Budget (the light board), in Italian', () {
    testWidgets('the display: use, what is free, the figures and the pace', (
      tester,
    ) async {
      await pump(tester, calm);

      expect(find.text('Budget'), findsOneWidget, reason: 'the header');
      expect(inFace('Utilizzo, dicembre'), findsOneWidget);
      expect(inFace('68'), findsOneWidget);
      expect(inFace('%'), findsOneWidget);
      expect(inFace(nb('1.216 € liberi')), findsOneWidget);
      expect(inFace(nb('2.584 di 3.800 €')), findsOneWidget);
      expect(inFace('oggi'), findsOneWidget);
      expect(inFace(nb('868 € oltre il ritmo.')), findsOneWidget);
      expect(lampLit(tester), isFalse);
    });

    testWidgets('the rows, most used first, with their percentage', (
      tester,
    ) async {
      await pump(tester, calm);

      expect(find.text('Tracciati'), findsOneWidget);
      expect(find.text('9'), findsOneWidget, reason: 'how many are tracked');
      expect(rowNames(tester).take(4), [
        'Ristoranti',
        'Altro',
        'Salute',
        'Bollette',
      ]);
      for (final (of, pct) in [
        ('312 di 250', '125%'),
        ('80 di 100', '80%'),
        ('118 di 150', '79%'),
        ('212 di 300', '71%'),
      ]) {
        expect(find.text(of), findsOneWidget, reason: of);
        expect(find.text(pct), findsOneWidget, reason: pct);
      }
    });

    testWidgets('only the row over its limit is orange', (tester) async {
      await pump(tester, calm);

      expect(colorOf(tester, '125%'), light.lampText);
      expect(colorOf(tester, '80%'), light.ink);
    });

    testWidgets('the way to the installment plans, with what they cost', (
      tester,
    ) async {
      final plan = Installment(
        id: 'p',
        userId: 'u',
        description: 'MacBook',
        totalAmount: 2299.2,
        installmentCount: 24,
        startDate: DateTime(2026, 6, 11),
      );
      final other = Installment(
        id: 'q',
        userId: 'u',
        description: 'Divano',
        totalAmount: 1080,
        installmentCount: 12,
        startDate: DateTime(2026, 3, 15),
      );
      final opened = await pump(
        tester,
        _Data(limits: calm.limits, spent: calm.spent, plans: [plan, other]),
      );

      expect(find.text('Pagamenti a rate'), findsOneWidget);
      expect(find.text(nb('185,80 € al mese')), findsOneWidget);

      await tap(tester, find.byKey(BudgetKeys.installments));
      expect(opened, ['/installments']);
    });

    testWidgets('with no plan running the row offers to add one', (
      tester,
    ) async {
      await pump(tester, calm);

      expect(find.text('Pagamenti a rate'), findsOneWidget);
      expect(find.text('Aggiungi un piano'), findsOneWidget);
    });

    testWidgets('the header key turns the order: by name, then by use', (
      tester,
    ) async {
      await pump(tester, calm);
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Ordina per nome'), findsOneWidget);

      await tap(tester, find.byKey(BudgetKeys.sort));
      expect(rowNames(tester).take(4), [
        'Affitto',
        'Alimentari',
        'Altro',
        'Auto',
      ]);
      expect(find.bySemanticsLabel('Ordina per utilizzo'), findsOneWidget);

      await tap(tester, find.byKey(BudgetKeys.sort));
      expect(rowNames(tester).first, 'Ristoranti');
      semantics.dispose();
    });
  });

  group('Quando si sfora (the board that overflows)', () {
    testWidgets('over 100%: the percentage, in words, with the lamp lit', (
      tester,
    ) async {
      await pump(tester, over);

      expect(inFace('104'), findsOneWidget);
      expect(inFace(nb('152 € oltre il budget')), findsOneWidget);
      expect(inFace(nb('3.952 di 3.800 €')), findsOneWidget);
      expect(
        inFace('Hai finito il budget con 17 giorni ancora davanti.'),
        findsOneWidget,
      );
      expect(inFace(nb('1.216 € liberi')), findsNothing);
      expect(lampLit(tester), isTrue);
    });

    testWidgets('130% reads 130, not 100', (tester) async {
      await pump(
        tester,
        const _Data(limits: {'Auto': 3800}, spent: {'Auto': 4940}),
      );

      expect(inFace('130'), findsOneWidget);
      expect(inFace('100'), findsNothing);
      expect(inFace(nb('1.140 € oltre il budget')), findsOneWidget);
      expect(lampLit(tester), isTrue);
    });

    testWidgets('exactly on the limit it is 100%, not over, lamp out', (
      tester,
    ) async {
      await pump(
        tester,
        const _Data(limits: {'Auto': 3800}, spent: {'Auto': 3800}),
      );

      expect(inFace('100'), findsOneWidget);
      expect(inFace(nb('0 € liberi')), findsOneWidget);
      expect(lampLit(tester), isFalse);
    });

    testWidgets('the rows: over ones orange, 99% and 93% in the ink', (
      tester,
    ) async {
      await pump(tester, over);

      expect(rowNames(tester).take(5), [
        'Ristoranti',
        'Auto',
        'Salute',
        'Alimentari',
        'Vestiti',
      ]);
      for (final pct in ['165%', '128%', '121%']) {
        expect(colorOf(tester, pct), light.lampText, reason: pct);
      }
      for (final pct in ['99%', '93%']) {
        expect(colorOf(tester, pct), light.ink, reason: pct);
      }
    });

    testWidgets('in the dark the percentage is the lamp itself', (
      tester,
    ) async {
      await pump(tester, over, brightness: Brightness.dark);

      expect(colorOf(tester, '165%'), StrumentoTokens.dark.lampText);
      expect(colorOf(tester, '99%'), StrumentoTokens.dark.ink);
      expect(lampLit(tester), isTrue);
    });

    testWidgets('one day left, and none left, each in its words', (
      tester,
    ) async {
      await pump(tester, over, today: DateTime(2026, 12, 30));
      expect(
        inFace('Hai finito il budget con 1 giorno ancora davanti.'),
        findsOneWidget,
      );

      await pump(tester, over, today: DateTime(2026, 12, 31));
      expect(
        inFace("Hai finito il budget, e oggi è l'ultimo giorno del mese."),
        findsOneWidget,
      );
    });

    testWidgets('the Home budget key lights its lamp for the same figures', (
      tester,
    ) async {
      await pump(tester, over);
      final screenLit = lampLit(tester);
      final screenSays = inFace(
        nb('152 € oltre il budget'),
      ).evaluate().isNotEmpty;

      // the very providers, on the Home
      await unmount(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...overrides(over, 'it'),
            accountsProvider.overrideWith((ref) => Stream.value(const [])),
            dashboardStatsProvider.overrideWithValue(
              AsyncData(
                DashboardStats(
                  totalBalance: 0,
                  monthlyIncome: 0,
                  monthlyExpenses: 0,
                  netFlow: 0,
                  recentTransactions: const [],
                ),
              ),
            ),
            pivaDeadlinesProvider.overrideWithValue(const []),
            reviewInboxCountProvider.overrideWithValue(0),
            toReceiveProvider.overrideWithValue(
              const AsyncData((total: 0.0, expenses: <Transaction>[])),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.buildTheme(brightness: Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('it'),
            home: Scaffold(body: HomeBody(now: now)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final homeLit = find
          .descendant(
            of: find.byKey(const Key('home-budget')),
            matching: find.byWidgetPredicate((w) => w is Lamp && w.on),
          )
          .evaluate()
          .isNotEmpty;
      expect(screenLit, isTrue);
      expect(homeLit, screenLit);
      expect(screenSays, isTrue);
      expect(find.text(nb('152 € oltre il budget')), findsOneWidget);
    });
  });

  group('in English', () {
    testWidgets('the display and the rows', (tester) async {
      await pump(tester, calm, language: 'en');

      expect(find.text('Budget'), findsOneWidget);
      expect(inFace('Used, December'), findsOneWidget);
      expect(inFace('68'), findsOneWidget);
      expect(inFace('€1,216 left'), findsOneWidget);
      expect(inFace('2,584 of €3,800'), findsOneWidget);
      expect(inFace('today'), findsOneWidget);
      expect(inFace('€868 ahead of pace.'), findsOneWidget);
      expect(find.text('Tracked'), findsOneWidget);
      expect(find.text('312 of 250'), findsOneWidget);
      expect(find.text('Installment payments'), findsOneWidget);
      expect(find.text('Add a plan'), findsOneWidget);
    });

    testWidgets('over the budget, and under the pace', (tester) async {
      await pump(tester, over, language: 'en');
      expect(inFace('104'), findsOneWidget);
      expect(inFace('€152 over budget'), findsOneWidget);
      expect(
        inFace('You have used up the budget with 17 days still ahead.'),
        findsOneWidget,
      );

      await pump(tester, calm, language: 'en', today: DateTime(2026, 12, 29));
      expect(inFace('Under pace.'), findsOneWidget);
    });
  });

  group('Limite di una categoria', () {
    Future<void> open(WidgetTester tester, String name) =>
        tap(tester, find.byKey(BudgetKeys.row(name)));

    Finder key(String id) => find.byKey(Keypad.keyOf(id));

    Future<void> type(WidgetTester tester, String keys) async {
      for (final k in keys.split('')) {
        await tester.tap(key(k));
        await tester.pump();
      }
    }

    String figure(WidgetTester tester) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(LimitKeys.figure),
            matching: find.byType(Text),
          ),
        )
        .first
        .data!;

    String caption(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(LimitKeys.caption)).data!;

    testWidgets('touching a row opens it on the limit and what is spent', (
      tester,
    ) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');

      expect(find.byType(SetBudgetModal), findsOneWidget);
      expect(find.text('Limite mensile'), findsOneWidget);
      expect(figure(tester), '250');
      expect(caption(tester), 'A dicembre ne hai già spesi 312.');
      expect(find.text('Aggiorna'), findsOneWidget);
      expect(find.text('Rimuovi'), findsOneWidget);
    });

    testWidgets('typing a new amount and Aggiorna writes the limit', (
      tester,
    ) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');

      for (var i = 0; i < 3; i++) {
        await tester.tap(key('back'));
        await tester.pump();
      }
      expect(figure(tester), '––,––', reason: 'emptied: dashes, never a zero');
      await type(tester, '300');
      expect(figure(tester), '300');

      await tester.tap(find.text('Aggiorna'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(finance.saved, hasLength(1));
      expect(finance.saved.single.category, 'Ristoranti');
      expect(finance.saved.single.limit, 300);
      expect(find.byType(SetBudgetModal), findsNothing);
      expect(find.text('Budget aggiornato'), findsOneWidget);
    });

    testWidgets('a decimal limit is typed with the language\'s separator', (
      tester,
    ) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');
      for (var i = 0; i < 3; i++) {
        await tester.tap(key('back'));
        await tester.pump();
      }
      await type(tester, '12.5');
      expect(figure(tester), '12,5');

      await tester.tap(find.text('Aggiorna'));
      await tester.pump();

      expect(finance.saved.single.limit, 12.5);
    });

    testWidgets('Rimuovi clears the limit and says so', (tester) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');

      await tester.tap(find.text('Rimuovi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(finance.cleared, ['Ristoranti']);
      expect(finance.saved, isEmpty);
      expect(find.byType(SetBudgetModal), findsNothing);
      expect(find.text('Budget rimosso'), findsOneWidget);
    });

    testWidgets('Rimuovi says so in a plain toast, with no Annulla', (
      tester,
    ) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');
      await tester.tap(find.text('Rimuovi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(finance.cleared, ['Ristoranti']);
      expect(find.text('Budget rimosso'), findsOneWidget);
      expect(find.text('Annulla'), findsNothing);
    });

    testWidgets(
      'an empty amount is refused on the display, in the lamp colour',
      (tester) async {
        await pump(tester, calm);
        await open(tester, 'Ristoranti');
        for (var i = 0; i < 3; i++) {
          await tester.tap(key('back'));
          await tester.pump();
        }

        await tester.tap(find.text('Aggiorna'));
        await tester.pump();

        expect(caption(tester), 'Inserisci un limite');
        expect(colorOf(tester, 'Inserisci un limite'), light.lampText);
        expect(finance.saved, isEmpty);
        expect(find.byType(SetBudgetModal), findsOneWidget);

        await type(tester, '5');
        expect(
          caption(tester),
          'A dicembre ne hai già spesi 312.',
          reason: 'the refusal goes away at the next key',
        );
      },
    );

    testWidgets('a zero is refused too', (tester) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');
      for (var i = 0; i < 3; i++) {
        await tester.tap(key('back'));
        await tester.pump();
      }
      await type(tester, '0');

      await tester.tap(find.text('Aggiorna'));
      await tester.pump();

      expect(caption(tester), 'Deve essere positivo');
      expect(finance.saved, isEmpty);
    });

    testWidgets('a failed write is said in the sheet, which stays open', (
      tester,
    ) async {
      finance.failWith = StateError('disk full');
      await pump(tester, calm, language: 'en');
      await open(tester, 'Ristoranti');
      await type(tester, '0');

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(
        caption(tester),
        'Error saving budget: Something went wrong. Try again.',
      );
      expect(colorOf(tester, caption(tester)), light.lampText);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(SetBudgetModal), findsOneWidget);

      await type(tester, '1');
      expect(caption(tester), 'You have already spent 312 in December.');
    });

    testWidgets('and so is a failed clear', (tester) async {
      finance.failWith = StateError('disk full');
      await pump(tester, calm, language: 'en');
      await open(tester, 'Ristoranti');

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(
        caption(tester),
        'Error saving budget: Something went wrong. Try again.',
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('leaving with a typed change asks first', (tester) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');
      await type(tester, '9');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
      expect(find.byType(SetBudgetModal), findsOneWidget);
    });

    testWidgets('leaving with nothing changed does not ask', (tester) async {
      await pump(tester, calm);
      await open(tester, 'Ristoranti');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsNothing);
      expect(find.byType(SetBudgetModal), findsNothing);
    });
  });

  group('a category with no limit', () {
    const withExtra = _Data(
      limits: {'Ristoranti': 250},
      spent: {'Ristoranti': 100, 'Svago': 40},
      extra: ['Svago', 'Auto'],
    );

    testWidgets('"Senza limite" lists the categories with none and what is '
        'spent on them; a touch opens their Limite', (tester) async {
      await pump(tester, withExtra);

      expect(find.text('Senza limite'), findsOneWidget);
      expect(find.byKey(BudgetKeys.untracked('Svago')), findsOneWidget);
      expect(find.byKey(BudgetKeys.untracked('Auto')), findsOneWidget);
      expect(
        find.byKey(BudgetKeys.untracked('Ristoranti')),
        findsNothing,
        reason: 'it has one already',
      );
      expect(
        find.descendant(
          of: find.byKey(BudgetKeys.untracked('Svago')),
          matching: find.text('40'),
        ),
        findsOneWidget,
        reason: 'what is spent on it this month',
      );

      await tap(tester, find.byKey(BudgetKeys.untracked('Svago')));
      expect(find.byType(SetBudgetModal), findsOneWidget);
      expect(find.text('Svago'), findsWidgets);
      expect(
        tester.widget<Text>(find.byKey(LimitKeys.caption)).data,
        'A dicembre ne hai già spesi 40.',
      );
      expect(find.text('Rimuovi'), findsNothing, reason: 'nothing to remove');
      expect(find.text('Salva'), findsOneWidget);

      await tester.tap(find.byKey(Keypad.keyOf('9')));
      await tester.tap(find.byKey(Keypad.keyOf('0')));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();

      expect(finance.saved.single.category, 'Svago');
      expect(finance.saved.single.limit, 90);
    });

    testWidgets('nothing spent yet says so', (tester) async {
      await pump(tester, withExtra);
      await tap(tester, find.byKey(BudgetKeys.untracked('Auto')));

      expect(
        tester.widget<Text>(find.byKey(LimitKeys.caption)).data,
        'A dicembre non hai ancora speso niente.',
      );
    });

    testWidgets('a category that has all its limits offers no more', (
      tester,
    ) async {
      await pump(tester, calm);
      expect(find.text('Senza limite'), findsNothing);
    });
  });

  group('empty, loading and error', () {
    testWidgets('categories but no limit: what a limit is for, and the way to '
        'give one', (tester) async {
      await pump(
        tester,
        const _Data(limits: {}, spent: {}, extra: ['Auto', 'Svago']),
      );

      expect(find.text('Nessun limite impostato'), findsOneWidget);
      expect(find.textContaining('Dai un limite mensile'), findsOneWidget);
      expect(inFace('––,––'), findsOneWidget, reason: 'no figure, no zero');
      expect(lampLit(tester), isFalse);
      expect(find.text('Tracciati'), findsNothing);

      // the way to give one is the list under it: a touch, no detour
      expect(find.text('Senza limite'), findsOneWidget);
      await tap(tester, find.byKey(BudgetKeys.untracked('Auto')));
      expect(find.byType(SetBudgetModal), findsOneWidget);
    });

    testWidgets('no expense category at all says to add some first', (
      tester,
    ) async {
      await pump(tester, const _Data(limits: {}, spent: {}));

      expect(find.text('Nessuna categoria di spesa'), findsOneWidget);
      expect(
        find.textContaining('Aggiungi prima le categorie'),
        findsOneWidget,
      );
      expect(find.text('Senza limite'), findsNothing);
    });

    testWidgets('while it loads: dashes and no rows, never a false zero', (
      tester,
    ) async {
      await pump(tester, calm, stats: const AsyncLoading(), settle: false);

      expect(inFace('––,––'), findsOneWidget);
      expect(find.text('Tracciati'), findsNothing);
      expect(lampLit(tester), isFalse);
      // the sheet has the shape of the rows to come, not a spinner
      expect(find.byType(SheetSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a failed read is the error card, with the way to retry', (
      tester,
    ) async {
      await pump(
        tester,
        calm,
        stats: AsyncError(StateError('disk full'), StackTrace.empty),
      );

      // what is safe, never the error's own words
      expect(find.text('Qualcosa non è andato'), findsOneWidget);
      expect(find.textContaining("resta dov'è"), findsOneWidget);
      expect(find.textContaining('disk full'), findsNothing);
      expect(find.text('Riprova'), findsOneWidget);
      expect(find.text('Tracciati'), findsNothing);
    });
  });

  group('the owner\'s share', () {
    testWidgets('a shared dinner counts only the owner\'s part, a '
        'reimbursement counts for nothing', (tester) async {
      final today = DateTime.now();
      Transaction tx(
        String id,
        double amount,
        String type, {
        double othersShare = 0,
        String? reimbursesId,
      }) => Transaction(
        id: id,
        accountId: 'a',
        amount: amount,
        date: today,
        description: id,
        category: 'Ristoranti',
        type: type,
        othersShare: othersShare,
        reimbursesId: reimbursesId,
      );

      tester.view
        ..physicalSize = const Size(384, 853) * 2.8125
        ..devicePixelRatio = 2.8125;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const BudgetScreen()),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...overrides(
              const _Data(limits: {'Ristoranti': 250}, spent: {}),
              'it',
              realStats: true,
            ),
            transactionsProvider(null).overrideWith(
              (ref) => Stream.value([
                tx('dinner', -100, 'expense', othersShare: 75),
                tx('back', 50, 'income', reimbursesId: 'dinner'),
              ]),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.buildTheme(brightness: Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('it'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('25 di 250'), findsOneWidget);
      expect(find.text('10%'), findsOneWidget);
      expect(inFace('10'), findsOneWidget, reason: 'the display, 25 of 250');
    });
  });

  group('over a real ledger', () {
    testWidgets('a limit written through the sheet reaches the list', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(384, 853) * 2.8125
        ..devicePixelRatio = 2.8125;
      addTearDown(tester.view.reset);
      final real = FinanceService(db, 'u');
      await tester.runAsync(() async {
        await real.addCategory(category('Svago'));
        await real.addCategory(category('Auto'));
        await real.upsertBudget(
          Budget(id: '', userId: 'u', category: 'Auto', limit: 200),
        );
      });
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const BudgetScreen()),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            financeServiceProvider.overrideWithValue(real),
            currencyProvider.overrideWithValue(
              NumberFormat.simpleCurrency(name: 'EUR', locale: 'it_IT'),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.buildTheme(brightness: Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('it'),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(find.byKey(BudgetKeys.row('Auto')), findsOneWidget);
      expect(find.byKey(BudgetKeys.row('Svago')), findsNothing);

      await tester.tap(find.byKey(BudgetKeys.untracked('Svago')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tester.tap(find.byKey(Keypad.keyOf('7')));
      await tester.tap(find.byKey(Keypad.keyOf('5')));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }

      expect(find.byKey(BudgetKeys.row('Svago')), findsOneWidget);
      expect(find.text('0 di 75'), findsOneWidget);
      expect(
        (await real.getBudgets()).map((b) => b.category),
        contains('Svago'),
      );
      // leave the stream providers before the database closes
      await unmount(tester);
    });
  });
}

/// A live stream closes on a zero-length timer once its widgets go away:
/// unmounting by hand runs it before the framework looks for pending timers.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}
