import 'dart:async';
import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/installments/installments_screen.dart';
import 'package:budgetti/features/installments/plan_screen.dart';
import 'package:budgetti/features/transactions/widgets/detail_parts.dart'
    show RataTicksBar;
import 'package:budgetti/core/detail_rules.dart' show RataTick;
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// The ledger of the test: the plans and the rows that can be tied to one, as a
/// live query would hand them out, changed by what the screens write.
class _World {
  _World(this.plans, this.txns);
  List<Installment> plans;
  List<Transaction> txns;
  final _changes = StreamController<void>.broadcast();

  Stream<T> _live<T>(T Function() read) => Stream.multi((c) {
    c.add(read());
    final sub = _changes.stream.listen((_) => c.add(read()));
    c.onCancel = sub.cancel;
  });

  Stream<List<Installment>> get planStream => _live(() => List.of(plans));
  Stream<List<Transaction>> get txnStream => _live(() => List.of(txns));
  void changed() => _changes.add(null);
}

/// A finance service that reads and writes the [_World] instead of a database:
/// the screens are followed from a tap to what they asked the service for.
class _WorldFinance extends FinanceService {
  _WorldFinance(super.db, super.userId, this.world);
  final _World world;

  /// A save that fails, as a full disk would.
  bool failSaves = false;

  @override
  Stream<List<Installment>> watchInstallments() => world.planStream;

  @override
  Stream<List<Transaction>> watchInstallmentRelevant() => world.txnStream;

  @override
  Future<void> upsertInstallment(Installment plan) async {
    if (failSaves) throw StateError('disk full');
    final saved = plan.copyWith(id: plan.id.isEmpty ? 'new-plan' : plan.id);
    final i = world.plans.indexWhere((p) => p.id == saved.id);
    i < 0 ? world.plans.add(saved) : world.plans[i] = saved;
    world.changed();
  }

  @override
  Future<void> deleteInstallment(String id) async {
    world.plans.removeWhere((p) => p.id == id);
    world.changed();
  }

  @override
  Future<void> linkTransactionToInstallment(
    String transactionId,
    String? installmentId,
  ) async {
    world.txns = [
      for (final t in world.txns)
        t.id == transactionId
            ? t.copyWith(
                installmentId: installmentId,
                clearInstallment: installmentId == null,
              )
            : t,
    ];
    world.changed();
  }
}

/// *Rate*, *Nuovo piano*, *Modifica piano* and *Eliminare il piano* of
/// `KitRate.png`: what the screens say from the plans, and what a tap asks of
/// the service. The rules of the rates are `installment_test.dart`'s.
void main() {
  setUpAll(() {
    _ensureSqlite();
    loadGeist();
  });

  // Monday 14 December 2026: MacBook is at its 7th rate (11 Dec), Divano at its
  // 9th (the 10th falls on the 15th).
  final now = DateTime(2026, 12, 14, 9);

  /// Italian puts a no-break space between a figure and its €.
  String nb(String s) => s.replaceAll(' €', ' €');

  Installment plan(
    String id,
    String name,
    double total,
    int count,
    DateTime first, {
    String? category,
    String? accountId,
  }) => Installment(
    id: id,
    userId: 'u',
    description: name,
    totalAmount: total,
    installmentCount: count,
    startDate: first,
    category: category,
    accountId: accountId,
  );

  // the three plans of the board
  final macbook = plan(
    'macbook',
    'MacBook',
    2299.2,
    24,
    DateTime(2026, 6, 11),
    category: 'Tecnologia',
    accountId: 'widiba',
  );
  final divano = plan('divano', 'Divano', 1080, 12, DateTime(2026, 3, 15));
  final lavatrice = plan(
    'lavatrice',
    'Lavatrice',
    420,
    6,
    DateTime(2026, 1, 15),
  );

  Category category(String id, String name, String type) => Category(
    id: id,
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0,
    type: type,
  );

  Transaction tx(
    String id,
    double amount,
    String name,
    DateTime date, {
    String? planId,
    String type = 'expense',
    String accountId = 'widiba',
  }) => Transaction(
    id: id,
    accountId: accountId,
    amount: amount,
    date: date,
    description: name,
    category: 'Tecnologia',
    type: type,
    installmentId: planId,
  );

  /// [n] charges tied to [planId], newest first, one a month before 11 Dec.
  List<Transaction> charges(String planId, String name, double rate, int n) => [
    for (var i = 0; i < n; i++)
      tx(
        '$planId-$i',
        -rate,
        'Rata $name',
        DateTime(2026, 12 - i, 11),
        planId: planId,
      ),
  ];

  List<Transaction> boardTxns() => [
    ...charges('macbook', 'MacBook', 95.8, 6),
    ...charges('divano', 'Divano', 90, 9),
    ...charges('lavatrice', 'Lavatrice', 70, 6),
  ];

  late AppDatabase db;
  late _World world;
  late _WorldFinance finance;

  setUp(() {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  /// The list screen in [language], over a ledger of [plans] and [txns].
  Future<void> pump(
    WidgetTester tester, {
    List<Installment>? plans,
    List<Transaction>? txns,
    String language = 'it',
    Brightness brightness = Brightness.light,
  }) async {
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    world = _World(plans ?? [macbook, divano, lavatrice], txns ?? boardTxns());
    finance = _WorldFinance(db, 'u', world);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeServiceProvider.overrideWithValue(finance),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(
              name: 'EUR',
              locale: language == 'it' ? 'it_IT' : 'en_US',
            ),
          ),
          categoriesProvider.overrideWith(
            (ref) => Stream.value([
              category('c1', 'Tecnologia', 'expense'),
              category('c2', 'Casa', 'expense'),
              category('c3', 'Stipendio', 'income'),
            ]),
          ),
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              Account(
                id: 'widiba',
                name: 'Widiba',
                balance: 0,
                currency: 'EUR',
                providerName: '',
              ),
              Account(
                id: 'revolut',
                name: 'Revolut',
                balance: 0,
                currency: 'EUR',
                providerName: '',
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
          home: InstallmentsScreen(now: now),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    // a long form builds its foot only when it is scrolled near
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        120,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle(); // the scroll has to be laid out before a touch
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder inFace(String text) => find.descendant(
    of: find.byKey(InstrumentDisplay.faceKey),
    matching: find.text(text),
  );

  group('Rate', () {
    testWidgets('the display: what is still to pay, per month, and how many '
        'plans run', (tester) async {
      await pump(tester);

      expect(find.text('Rate'), findsOneWidget, reason: 'the header');
      expect(inFace('Ancora da pagare'), findsOneWidget);
      // 17 rates of 95,80 and 3 of 90,00
      expect(inFace('1.898,60'), findsOneWidget);
      expect(inFace(nb('185,80 € al mese, 2 piani attivi.')), findsOneWidget);
    });

    testWidgets('no lamp: a rate with no movement is not a decision', (
      tester,
    ) async {
      await pump(tester);

      final display = tester.widget<InstrumentDisplay>(
        find.byType(InstrumentDisplay),
      );
      expect(display.lamp, isFalse);
    });

    testWidgets('the running plans first, the settled one after', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Attivi'), findsOneWidget);
      expect(find.text('Estinti'), findsOneWidget);
      final macbookAt = tester.getTopLeft(
        find.byKey(InstallmentKeys.row('macbook')),
      );
      final divanoAt = tester.getTopLeft(
        find.byKey(InstallmentKeys.row('divano')),
      );
      final lavatriceAt = tester.getTopLeft(
        find.byKey(InstallmentKeys.row('lavatrice')),
      );
      expect(macbookAt.dy, lessThan(divanoAt.dy));
      expect(divanoAt.dy, lessThan(lavatriceAt.dy));
      // the count of each section, at its right
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('a row: what a rate is and when the next is due, how many '
        'are paid and linked, what is left', (tester) async {
      await pump(tester);

      Finder inRow(String id, String text) => find.descendant(
        of: find.byKey(InstallmentKeys.row(id)),
        matching: find.text(text),
      );
      expect(inRow('macbook', 'MacBook'), findsOneWidget);
      expect(inRow('macbook', "95,80 l'11 gen"), findsOneWidget);
      expect(inRow('macbook', '7/24 pagate, 6 collegate'), findsOneWidget);
      expect(inRow('macbook', 'restano 1.628,60'), findsOneWidget);

      expect(inRow('divano', '90,00 il 15 dic'), findsOneWidget);
      expect(inRow('divano', '9/12 pagate, 9 collegate'), findsOneWidget);
      expect(inRow('divano', 'restano 270,00'), findsOneWidget);

      expect(inRow('lavatrice', '70,00 al mese'), findsOneWidget);
      expect(inRow('lavatrice', '6/6 pagate, 6 collegate'), findsOneWidget);
      expect(inRow('lavatrice', 'Estinto'), findsOneWidget);
    });

    testWidgets('a tick a rate: tied to a movement, paid with none, to come', (
      tester,
    ) async {
      await pump(tester);

      List<RataTick> ticks(String id) => tester
          .widget<RataTicksBar>(
            find.descendant(
              of: find.byKey(InstallmentKeys.row(id)),
              matching: find.byType(RataTicksBar),
            ),
          )
          .ticks;
      // 7 paid by the calendar, 6 with a movement: one is an outline
      expect(ticks('macbook'), [
        ...List.filled(6, RataTick.linked),
        RataTick.unlinked,
        ...List.filled(17, RataTick.future),
      ]);
      expect(ticks('divano'), [
        ...List.filled(9, RataTick.linked),
        ...List.filled(3, RataTick.future),
      ]);
      expect(ticks('lavatrice'), List.filled(6, RataTick.linked));
    });

    testWidgets('a plan of a hundred and twenty rates still fits its row', (
      tester,
    ) async {
      final mortgage = plan(
        'mortgage',
        'Mutuo',
        120000,
        120,
        DateTime(2026, 6, 1),
      );
      await pump(tester, plans: [mortgage], txns: const []);

      expect(find.text('Mutuo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('English', (tester) async {
      await pump(tester, language: 'en');

      expect(find.text('Installments'), findsOneWidget);
      expect(inFace('Still to pay'), findsOneWidget);
      expect(inFace('1,898.60'), findsOneWidget);
      expect(inFace('€185.80 a month, 2 active plans.'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      // the section, and the word on the settled plan's row
      expect(find.text('Settled'), findsNWidgets(2));
      expect(find.text('7/24 paid, 6 linked'), findsOneWidget);
      expect(find.text('95.80 on 11 Jan'), findsOneWidget);
      expect(find.text('1,628.60 left'), findsOneWidget);
    });

    testWidgets('no plans: it says so and offers one', (tester) async {
      await pump(tester, plans: const [], txns: const []);

      expect(find.text('Nessun piano'), findsOneWidget);
      expect(find.byKey(InstallmentKeys.addEmpty), findsOneWidget);

      await tap(tester, find.byKey(InstallmentKeys.addEmpty));

      expect(find.byType(PlanScreen), findsOneWidget);
    });
  });

  group('Eliminare il piano', () {
    Future<void> swipe(WidgetTester tester, String id) async {
      await tester.drag(
        find.byKey(InstallmentKeys.row(id)),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a swipe asks first, in words, and Annulla deletes nothing', (
      tester,
    ) async {
      await pump(tester);

      await swipe(tester, 'lavatrice');

      expect(find.byType(ConfirmSheet), findsOneWidget);
      expect(find.text('Eliminare il piano?'), findsOneWidget);
      expect(
        find.text(
          '«Lavatrice» verrà rimosso. I movimenti collegati restano nel registro.',
        ),
        findsOneWidget,
      );

      await tap(tester, find.text('Annulla'));

      expect(world.plans.map((p) => p.id), contains('lavatrice'));
      expect(find.byKey(InstallmentKeys.row('lavatrice')), findsOneWidget);
    });

    testWidgets('Elimina deletes the plan and its row goes', (tester) async {
      await pump(tester);

      await swipe(tester, 'lavatrice');
      await tap(tester, find.text('Elimina'));

      expect(world.plans.map((p) => p.id), ['macbook', 'divano']);
      expect(find.byKey(InstallmentKeys.row('lavatrice')), findsNothing);
      expect(find.text('Estinti'), findsNothing);
    });
  });

  group('Nuovo piano', () {
    Future<void> open(WidgetTester tester) async {
      await tap(tester, find.byKey(InstallmentKeys.add));
    }

    Future<void> fill(
      WidgetTester tester, {
      String name = 'Divano',
      String total = '1080',
      String? count,
    }) async {
      await tester.enterText(find.byKey(PlanKeys.description), name);
      await tester.enterText(find.byKey(PlanKeys.total), total);
      if (count != null) {
        await tester.enterText(find.byKey(PlanKeys.count), count);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('the + key opens it, and the display waits for a total and '
        'rates', (tester) async {
      await pump(tester);
      await open(tester);

      expect(find.text('Nuovo piano'), findsOneWidget);
      expect(inFace('La rata mensile'), findsOneWidget);
      expect(
        tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).figure,
        isNull,
        reason: 'dashes, not a zero',
      );
      expect(find.text('La rata mensile appare qui'), findsOneWidget);
      // the form draws the board's calendar and chevrons, and no lamp is lit
      expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
      expect(
        tester.widgetList<Lamp>(find.byType(Lamp)).where((l) => l.on),
        isEmpty,
      );
    });

    testWidgets('the rate is worked out as you type', (tester) async {
      await pump(tester);
      await open(tester);

      await fill(tester, count: '12');

      expect(inFace('90,00'), findsOneWidget);
      // the first rate is today: the twelfth is in November
      expect(
        inFace(nb("12 rate da 90,00 €, l'ultima a novembre 2027.")),
        findsOneWidget,
      );
    });

    testWidgets('the number of rates has two keys, and stops at one', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '2');

      await tap(tester, find.byKey(PlanKeys.plus));
      expect(find.text('3'), findsOneWidget);
      expect(inFace('360,00'), findsOneWidget);

      await tap(tester, find.byKey(PlanKeys.minus));
      await tap(tester, find.byKey(PlanKeys.minus));
      await tap(tester, find.byKey(PlanKeys.minus));
      expect(find.text('1'), findsOneWidget, reason: 'never below one');
      expect(inFace('1.080,00'), findsOneWidget);
    });

    testWidgets('Aggiungi un piano saves what was typed and closes', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '12');

      await tap(tester, find.byKey(PlanKeys.save));

      final saved = world.plans.singleWhere((p) => p.id == 'new-plan');
      expect(saved.description, 'Divano');
      expect(saved.totalAmount, 1080);
      expect(saved.installmentCount, 12);
      expect(DateUtils.isSameDay(saved.startDate, now), isTrue);
      expect(saved.category, isNull);
      expect(find.byType(PlanScreen), findsNothing);
      expect(find.byKey(InstallmentKeys.row('new-plan')), findsOneWidget);
    });

    testWidgets('what is missing is said on its tile and nothing is saved', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);

      await tap(tester, find.byKey(PlanKeys.save));

      expect(find.text('Obbligatorio'), findsOneWidget);
      expect(find.text('Non valido'), findsNWidgets(2), reason: 'total, rates');
      expect(world.plans, hasLength(3));
      expect(find.byType(PlanScreen), findsOneWidget);
    });

    testWidgets('a down payment comes off before the rate', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '500', count: '2');
      await tester.enterText(find.byKey(PlanKeys.down), '160');
      await tester.pumpAndSettle();

      expect(inFace('170,00'), findsOneWidget);
      expect(
        inFace(
          '${nb("2 rate da 170,00 €, l'ultima a gennaio 2027.")}\n'
          '${nb('Più 160,00 € di acconto.')}',
        ),
        findsOneWidget,
      );
      await tap(tester, find.byKey(PlanKeys.save));

      final saved = world.plans.singleWhere((p) => p.id == 'new-plan');
      expect(saved.downPayment, 160);
      expect(saved.schedule, isEmpty);
      expect(saved.rates.first.amount, 170);
    });

    testWidgets('a down payment as big as the total is refused', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '500', count: '2');
      await tester.enterText(find.byKey(PlanKeys.down), '500');
      await tap(tester, find.byKey(PlanKeys.save));

      expect(find.text('Meno del totale'), findsOneWidget);
      expect(world.plans, hasLength(3));
    });

    testWidgets('rates by hand start from the equal split, and are saved only '
        'once they add up', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '500', count: '2');
      await tester.enterText(find.byKey(PlanKeys.down), '160');
      await tap(tester, find.byKey(PlanKeys.byHand));

      expect(find.byKey(PlanKeys.date), findsNothing, reason: 'a day per rate');
      // the two fields, and the first rate on the display
      expect(find.text('170,00'), findsNWidgets(3));
      expect(find.text(nb('Le rate fanno il conto: 340,00 €.')), findsOneWidget);

      await tester.enterText(find.byKey(PlanKeys.rateAmount(0)), '140');
      await tester.pumpAndSettle();
      expect(find.text(nb('Restano 30,00 € da assegnare.')), findsOneWidget);
      await tap(tester, find.byKey(PlanKeys.save));
      expect(world.plans, hasLength(3), reason: 'it does not add up yet');

      await tester.enterText(find.byKey(PlanKeys.rateAmount(1)), '200');
      await tap(tester, find.byKey(PlanKeys.save));

      final saved = world.plans.singleWhere((p) => p.id == 'new-plan');
      expect(saved.downPayment, 160);
      expect([for (final r in saved.schedule) r.amount], [140, 200]);
      expect(saved.installmentCount, 2);
    });

    testWidgets('a count retyped keeps the rates already typed', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '340', count: '2');
      await tap(tester, find.byKey(PlanKeys.byHand));
      await tester.enterText(find.byKey(PlanKeys.rateAmount(1)), '200');

      await tester.enterText(find.byKey(PlanKeys.count), '');
      await tester.pumpAndSettle();
      expect(find.byKey(PlanKeys.rateAmount(0)), findsNothing);
      await tester.enterText(find.byKey(PlanKeys.count), '3');
      await tester.pumpAndSettle();

      expect(find.text('200'), findsOneWidget);
      expect(find.byKey(PlanKeys.rateAmount(2)), findsOneWidget);
    });

    testWidgets('a total of nothing is refused as it is', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '0', count: '3');

      await tap(tester, find.byKey(PlanKeys.save));

      expect(find.text('Deve essere positivo'), findsOneWidget);
      expect(world.plans, hasLength(3));
    });

    testWidgets('too many rates are refused, and a typed huge count is safe', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await fill(tester, total: '1080', count: '99999999999');

      expect(
        tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).figure,
        isNull,
        reason: 'no preview for a count no plan has',
      );
      await tap(tester, find.byKey(PlanKeys.save));

      expect(find.text('Al massimo 999'), findsOneWidget);
      expect(world.plans, hasLength(3));
    });

    testWidgets('a failed save is said on the screen, which stays', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '4');
      finance.failSaves = true;

      await tap(tester, find.byKey(PlanKeys.save));

      expect(find.textContaining('Qualcosa è andato storto'), findsOneWidget);
      expect(find.byType(PlanScreen), findsOneWidget);
      expect(world.plans, hasLength(3));
    });

    testWidgets('the first rate day is a calendar touch away', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '3');
      expect(find.text('14 dicembre 2026'), findsOneWidget);

      await tap(tester, find.byKey(PlanKeys.date));
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('20 dicembre 2026'), findsOneWidget);
      await tap(tester, find.byKey(PlanKeys.save));
      expect(
        world.plans.singleWhere((p) => p.id == 'new-plan').startDate,
        DateTime(2026, 12, 20),
      );
    });

    testWidgets('the category and the account are chosen from a list, and '
        'both may stay empty', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '3');

      await tap(tester, find.byKey(PlanKeys.category));
      // expenses only, and a way to say none
      expect(find.byKey(choiceRowKey('Tecnologia')), findsOneWidget);
      expect(find.byKey(choiceRowKey('Casa')), findsOneWidget);
      expect(find.byKey(choiceRowKey('Stipendio')), findsNothing);
      expect(find.byKey(choiceNoneKey), findsOneWidget);
      await tap(tester, find.byKey(choiceRowKey('Casa')));

      await tap(tester, find.byKey(PlanKeys.account));
      await tap(tester, find.byKey(choiceRowKey('revolut')));

      await tap(tester, find.byKey(PlanKeys.save));
      final saved = world.plans.singleWhere((p) => p.id == 'new-plan');
      expect(saved.category, 'Casa');
      expect(saved.accountId, 'revolut');
    });

    testWidgets('closing with something typed asks before it is lost', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await fill(tester, count: '3');

      await tap(tester, find.byType(RoundKey).first);
      expect(find.text('Scartare le modifiche?'), findsOneWidget);

      await tap(tester, find.text('Continua'));
      expect(find.byType(PlanScreen), findsOneWidget);

      await tap(tester, find.byType(RoundKey).first);
      await tap(tester, find.text('Scarta'));
      expect(find.byType(PlanScreen), findsNothing);
      expect(world.plans, hasLength(3));
    });

    testWidgets('closing an untouched form asks nothing', (tester) async {
      await pump(tester);
      await open(tester);

      await tap(tester, find.byType(RoundKey).first);

      expect(find.byType(PlanScreen), findsNothing);
    });
  });

  group('Modifica piano', () {
    testWidgets('closing it untouched asks nothing', (tester) async {
      await pump(tester);
      await tap(tester, find.byKey(InstallmentKeys.row('macbook')));

      await tap(tester, find.byType(RoundKey).first);

      expect(find.byType(PlanScreen), findsNothing);
      expect(find.byType(ConfirmSheet), findsNothing);
    });

    Future<void> openMacbook(
      WidgetTester tester, {
      List<Transaction>? txns,
      String language = 'it',
    }) async {
      await pump(tester, txns: txns, language: language);
      await tap(tester, find.byKey(InstallmentKeys.row('macbook')));
    }

    testWidgets('the fields as tiles, the rate in the Rate tile', (
      tester,
    ) async {
      await openMacbook(tester);

      expect(find.text('Modifica piano'), findsOneWidget);
      expect(find.text('Per cosa è'), findsOneWidget);
      expect(find.text('Prima rata il'), findsOneWidget);
      expect(find.text('11 giu 2026'), findsOneWidget);
      expect(find.text('Tecnologia'), findsOneWidget);
      expect(find.text('Widiba'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(PlanKeys.description))
            .controller!
            .text,
        'MacBook',
      );
      expect(
        tester.widget<TextField>(find.byKey(PlanKeys.total)).controller!.text,
        '2.299,20',
      );
      expect(find.text(nb(', da 95,80 €')), findsOneWidget);
      // the grid has the currency inline and none of the form's icons
      expect(find.text(' €'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      expect(find.byType(InstrumentDisplay), findsNothing);
    });

    testWidgets('no lamp lit, even with a rate missing', (tester) async {
      await openMacbook(tester);

      expect(find.byKey(PlanKeys.missingMark), findsOneWidget);
      expect(
        tester.widgetList<Lamp>(find.byType(Lamp)).where((l) => l.on),
        isEmpty,
      );
    });

    testWidgets('the linked payments: how many of the due, what is missing, '
        'and a row each', (tester) async {
      await openMacbook(tester);

      expect(find.text('Pagamenti collegati'), findsOneWidget);
      expect(find.text('6 di 7'), findsOneWidget);
      expect(find.text('1 rata scaduta non ha un movimento.'), findsOneWidget);
      expect(find.byKey(PlanKeys.missingMark), findsOneWidget);
      expect(find.byKey(PlanKeys.linked('macbook-0')), findsOneWidget);
      expect(find.text('11 dicembre, Widiba'), findsOneWidget);
      expect(find.text('−95,80'), findsNWidgets(6));
    });

    testWidgets('every rate due is accounted for: the neutral mark goes', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester, find.byKey(InstallmentKeys.row('divano')));

      expect(find.text('9 di 9'), findsOneWidget);
      expect(
        find.text('Tutte le rate scadute finora sono registrate.'),
        findsOneWidget,
      );
      expect(find.byKey(PlanKeys.missingMark), findsNothing);
    });

    testWidgets('Scollega takes a payment off the plan', (tester) async {
      await openMacbook(tester);

      await tap(tester, find.byKey(PlanKeys.unlink('macbook-0')));

      expect(
        world.txns.singleWhere((t) => t.id == 'macbook-0').installmentId,
        isNull,
      );
      expect(find.byKey(PlanKeys.linked('macbook-0')), findsNothing);
      expect(find.text('5 di 7'), findsOneWidget);
      expect(
        find.text('2 rate scadute non hanno un movimento.'),
        findsOneWidget,
      );
    });

    testWidgets('Collega offers the expenses tied to no plan, by sign, and '
        'ties the chosen one', (tester) async {
      await openMacbook(
        tester,
        txns: [
          ...charges('macbook', 'MacBook', 95.8, 6),
          tx('real-expense', -10, 'real-expense', DateTime(2026, 12, 1)),
          // a row typed as an income that goes out is still an outgoing one
          tx(
            'income-typed-outgoing',
            -5,
            'income-typed-outgoing',
            DateTime(2026, 11, 30),
            type: 'income',
          ),
          tx(
            'positive-expense',
            11.95,
            'positive-expense',
            DateTime(2026, 11, 29),
          ),
          tx(
            'of-divano',
            -90,
            'of-divano',
            DateTime(2026, 11, 28),
            planId: 'divano',
          ),
        ],
      );

      await tap(tester, find.byKey(PlanKeys.attach));

      expect(find.byKey(choiceRowKey('real-expense')), findsOneWidget);
      expect(find.byKey(choiceRowKey('income-typed-outgoing')), findsOneWidget);
      expect(find.byKey(choiceRowKey('positive-expense')), findsNothing);
      expect(find.byKey(choiceRowKey('of-divano')), findsNothing);

      await tap(tester, find.byKey(choiceRowKey('real-expense')));

      expect(
        world.txns.singleWhere((t) => t.id == 'real-expense').installmentId,
        'macbook',
      );
      expect(find.byKey(PlanKeys.linked('real-expense')), findsOneWidget);
      expect(find.text('7 di 7'), findsOneWidget);
    });

    testWidgets('nothing to attach: the list says so', (tester) async {
      await openMacbook(tester, txns: charges('macbook', 'MacBook', 95.8, 6));

      await tap(tester, find.byKey(PlanKeys.attach));

      expect(find.text('Nessuna spesa da collegare.'), findsOneWidget);
    });

    testWidgets('Aggiorna piano saves the edit on the same plan', (
      tester,
    ) async {
      await openMacbook(tester);

      await tester.enterText(find.byKey(PlanKeys.description), 'MacBook Pro');
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(PlanKeys.save));

      final saved = world.plans.singleWhere((p) => p.id == 'macbook');
      expect(saved.description, 'MacBook Pro');
      expect(saved.totalAmount, 2299.2);
      expect(saved.installmentCount, 24);
      expect(saved.category, 'Tecnologia');
      expect(saved.accountId, 'widiba');
      expect(world.plans, hasLength(3), reason: 'no second plan');
      expect(find.byType(PlanScreen), findsNothing);
    });

    testWidgets('English', (tester) async {
      await openMacbook(tester, language: 'en');

      expect(find.text('Edit plan'), findsOneWidget);
      expect(find.text('Linked payments'), findsOneWidget);
      expect(find.text('6 of 7'), findsOneWidget);
      expect(
        find.text('1 installment that fell due has no transaction.'),
        findsOneWidget,
      );
      expect(find.text('Update plan'), findsOneWidget);
      expect(find.text('Attach'), findsOneWidget);
    });
  });
}
