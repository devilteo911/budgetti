import 'dart:async' show StreamController;
import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/add_rules.dart' show tileDate;
import 'package:budgetti/core/piva_rules.dart' show ReceiptKind;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/features/piva/piva_deadline_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_tab.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:sqlite3/open.dart' as sqlite3open;

import 'fixtures/load_geist.dart';
import 'fixtures/piva_pump.dart';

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

// Compensi of the current year and of the year before: the second is what the
// deductible contributions of the first are made of (acconti and saldo).
const _thisYear = 30000.0;
const _lastYear = 20000.0;

/// The deadlines inside the whole Partita IVA screen: that the estimate's
/// deducted contributions follow the accountant's official amounts, and that a
/// deadline added from "Tutte le scadenze" reaches the list through the database's
/// own streams. Made-up profile and ledger only; every expected figure is the
/// engine's.
void main() {
  setUpAll(() {
    _ensureSqlite();
    return loadGeist();
  });

  final year = DateTime.now().year;
  final en = AppLocalizationsEn();
  final money = NumberFormat.simpleCurrency(locale: 'en_US', name: 'EUR');

  final profile = pivaProfile(
    fundType: 'gestione_separata',
    startYear: year - 2,
  );

  Transaction income(double amount, DateTime date) => Transaction(
    id: 'invoice-${date.year}',
    accountId: 'a',
    amount: amount,
    date: date,
    description: 'Invoice',
    category: 'Freelance',
    type: 'income',
  );

  /// Drift streams answer in real time, not in the test clock: a few real
  /// milliseconds, then a frame, until [finder] is on screen.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    expect(finder, findsWidgets);
  }

  /// What a line of the receipt prints, as a number: the separators and the real
  /// minus come off.
  double shown(WidgetTester tester, ReceiptKind kind) {
    final texts = textsIn(tester, find.byKey(PivaReceipt.rowKey(kind)));
    return double.parse(texts.last.replaceAll(RegExp(r'[^0-9.]'), ''));
  }

  /// The estimate of the current year as the engine derives it from [payments]:
  /// the same chain the screen runs, written out.
  PivaYear expected(
    List<Transaction> txns,
    List<PivaPaymentData> payments,
    DateTime now,
  ) => estimateYear(
    profile,
    _thisYear,
    year,
    contributionsDeductible(deadlines(profile, txns, payments, now), year),
  );

  testWidgets('no profile: the calendar is not mounted, the question stays', (
    tester,
  ) async {
    await pumpPiva(tester, noProfile: true);

    expect(find.byKey(PivaDeadlinesKeys.all), findsNothing);
    expect(find.text(AppLocalizationsEn().pivaDlNext), findsNothing);
    expect(find.byKey(PivaKeys.setUp), findsOneWidget);
  });

  testWidgets(
    'an official contributions row of 1,000 moves "Contributi versati" by exactly 1,000 '
    'and the imposta sostitutiva down',
    (tester) async {
      final now = DateTime.now();
      final txns = [
        income(_lastYear, DateTime(year - 1, 3, 10, 12)),
        income(_thisYear, DateTime(year, 1, 15, 12)),
      ];
      final payments = StreamController<List<PivaPaymentData>>();
      addTearDown(payments.close);
      payments.add(const []);
      await pumpPiva(
        tester,
        profile: profile,
        txns: txns,
        paymentStream: payments.stream,
        year: year,
        now: now,
        locale: const Locale('en'),
      );
      await tester.tap(find.byKey(InstrumentSegments.hitKey(PivaTab.estimate)));
      await tester.pumpAndSettle();

      final before = expected(txns, const [], now);
      expect(
        before.contributionsPaid,
        greaterThan(0),
        reason: 'the year before leaves something to deduct',
      );
      final paidBefore = shown(tester, ReceiptKind.contributions);
      final taxBefore = shown(tester, ReceiptKind.tax);
      expect(paidBefore, closeTo(before.contributionsPaid, 0.005));
      expect(taxBefore, closeTo(before.tax, 0.005));

      // Added by hand (empty key) and due this year: it adds to the estimated rows
      // of the year instead of replacing one, so the deduction grows by its amount.
      final official = PivaPaymentData(
        id: 'official',
        key: '',
        kind: 'contributi',
        label: 'Contributi test',
        dueDate: DateTime(year, 3, 1, 12),
        amount: 1000,
        paidDate: null,
        note: '',
      );
      payments.add([official]);
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      final after = expected(txns, [official], now);
      expect(
        after.contributionsPaid,
        closeTo(before.contributionsPaid + 1000, 0.005),
      );
      expect(after.tax, lessThan(before.tax));
      final paidAfter = shown(tester, ReceiptKind.contributions);
      final taxAfter = shown(tester, ReceiptKind.tax);
      expect(paidAfter, closeTo(after.contributionsPaid, 0.005));
      expect(paidAfter - paidBefore, closeTo(1000, 0.005));
      expect(taxAfter, closeTo(after.tax, 0.005));
      expect(taxAfter, lessThan(taxBefore));
      // The same row is in the whole calendar.
      await tester.tap(
        find.byKey(InstrumentSegments.hitKey(PivaTab.deadlines)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Contributi test'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Contributi test'), findsOneWidget);
    },
  );

  testWidgets(
    'Add deadline from "Tutte le scadenze": the row shows up as official with a zero '
    'amount, with nothing reloaded, and the table holds it',
    (tester) async {
      tester.view
        ..physicalSize = const Size(384, 853) * 2.8125
        ..devicePixelRatio = 2.8125;
      addTearDown(tester.view.reset);
      final db = AppDatabase.forExecutor(NativeDatabase.memory());
      addTearDown(db.close);
      final finance = FinanceService(db, 'u');
      await tester.runAsync(
        () => finance.savePivaProfile(
          PivaProfileInput(
            atecoCode: '62.01',
            coefficient: 67,
            startYear: year - 1,
            startupRate: false,
            fundType: 'gestione_separata',
            fundName: '',
            subjectiveRate: 0,
            integrativeRate: 0,
            minSubjective: 0,
            minIntegrative: 0,
            inpsReduction: false,
            incomeCategories: const ['Freelance'],
            declaredIncome: const {},
            fundYear: 0,
            under35: false,
          ),
        ),
      );

      // The real providers over the in-memory database; the screen pops through
      // GoRouter, so the screens are routed pages.
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const PivaScreen()),
          GoRoute(
            path: pivaAllDeadlinesPath,
            builder: (_, _) => const PivaDeadlinesScreen(),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            financeServiceProvider.overrideWithValue(finance),
            currencyProvider.overrideWithValue(money),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            // The app's own theme.
            theme: AppTheme.buildTheme(brightness: Brightness.light),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await waitFor(tester, find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();
      // No income, so no estimated rows: the display has nothing next.
      expect(find.text(en.pivaDlNothingUpcoming), findsOneWidget);

      await tester.tap(find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();
      expect(find.text(en.pivaDlEmpty), findsOneWidget);

      await tester.tap(find.byKey(PivaDeadlinesScreenKeys.add));
      await tester.pumpAndSettle();
      expect(find.byType(PivaDeadlineScreen), findsOneWidget);

      // Kind, label, amount, day.
      await tester.tap(find.byKey(PivaDeadlineKeys.kind));
      await tester.pumpAndSettle();
      // The choice sheet is the only other place the name is drawn.
      await tester.tap(find.text(pivaContributions));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.label),
          matching: find.byType(TextField),
        ),
        'Bollo',
      );
      await tester.pump();
      await tester.tap(find.byKey(Keypad.keyOf('0')));
      await tester.pump();
      await tester.tap(find.byKey(PivaDeadlineKeys.due));
      await tester.pumpAndSettle();
      // The picker opens on today's month: the 15th is in every one.
      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('15'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, 15);
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.due),
          // "Today" when the 15th is today: the tile reads the day like Aggiungi's
          matching: find.text(
            tileDate(
              day,
              now,
              today: en.movToday,
              yesterday: en.movYesterday,
              locale: 'en',
            ),
          ),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(Keypad.keyOf('save')));
      await tester.tap(find.byKey(Keypad.keyOf('save')));
      await waitFor(tester, find.text('Bollo'));
      await tester.pumpAndSettle();

      expect(find.byType(PivaDeadlineScreen), findsNothing);
      expect(find.text(en.pivaDlEmpty), findsNothing);
      final saved = (await tester.runAsync(
        () => db.select(db.pivaPayments).get(),
      ))!.single;
      final row = find.byKey(PivaDeadlinesScreenKeys.row(saved.id));
      expect(
        find.descendant(of: row, matching: find.text('0.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text('${pivaDay(day, 'en')}, ${en.pivaKindOfficial}'),
        ),
        findsOneWidget,
      );

      expect(saved.key, '');
      expect(saved.kind, 'contributi');
      expect(saved.label, 'Bollo');
      expect(saved.amount, 0);
      expect(saved.dueDate, DateTime(day.year, day.month, day.day, 12));
      expect(saved.paidDate, isNull);
      expect(saved.isDeleted, isFalse);

      // Let go of the streams before the database closes.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
