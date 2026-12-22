import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart'
    show AppDatabase, TransactionsCompanion;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/transactions/to_receive_screen.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/detail_sheets.dart'
    show linkSheetButtonKey, linkSheetRowKey;
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/drift.dart' show Value;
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

/// The *Da ricevere* screen: what the others still owe, a shared expense a row.
/// The figures are `receivable` on the raw rows (covered in
/// receivables_providers_test.dart); here the screen is followed from the rows
/// to the ledger.
void main() {
  setUpAll(() {
    _ensureSqlite();
    loadGeist();
  });

  final currency = NumberFormat.simpleCurrency(name: 'EUR', locale: 'en_US');
  final now = DateTime(2026, 12, 15, 12);

  late AppDatabase db;
  late FinanceService finance;

  Future<T> real<T>(WidgetTester tester, Future<T> Function() f) async =>
      (await tester.runAsync(f)) as T;

  /// Inserts a row and hands back the model the providers would carry.
  Future<Transaction> put(
    WidgetTester tester,
    String id,
    double amount,
    DateTime date, {
    String description = '',
    double othersShare = 0,
    String? reimbursesId,
  }) async {
    final type = amount < 0 ? 'expense' : 'income';
    await real(
      tester,
      () => db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: id,
              userId: const Value('u'),
              accountId: const Value('acc'),
              amount: amount,
              description: description,
              category: 'Eating out',
              type: Value(type),
              date: date,
              othersShare: Value(othersShare),
              reimbursesId: Value(reimbursesId),
            ),
          ),
    );
    return Transaction(
      id: id,
      accountId: 'acc',
      amount: amount,
      date: date,
      description: description,
      category: 'Eating out',
      type: type,
      othersShare: othersShare,
      reimbursesId: reimbursesId,
    );
  }

  Future<Transaction> row(WidgetTester tester, String id) async {
    final r = await real(
      tester,
      () => (db.select(
        db.transactions,
      )..where((t) => t.id.equals(id))).getSingle(),
    );
    return Transaction(
      id: r.id,
      accountId: r.accountId ?? '',
      amount: r.amount,
      date: r.date,
      description: r.description,
      category: r.category,
      type: r.type,
      othersShare: r.othersShare,
      reimbursesId: r.reimbursesId,
    );
  }

  /// [rows] is what the share-relevant watch would hold; [window] the 12 months
  /// the incomes to link are looked for in.
  Future<void> pump(
    WidgetTester tester,
    List<Transaction>? rows, {
    List<Transaction>? window,
    Widget Function(Widget screen)? wrap,
  }) async {
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    final screen = ToReceiveScreen(now: now);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currencyProvider.overrideWithValue(currency),
          financeServiceProvider.overrideWithValue(finance),
          // null: the rows have not come yet
          shareTransactionsProvider.overrideWith(
            (ref) => rows == null
                ? const Stream<List<Transaction>>.empty()
                : Stream.value(rows),
          ),
          transactionsProvider(
            null,
          ).overrideWith((ref) => Stream.value(window ?? rows ?? const [])),
          // what the page of an expense watches when a row is opened
          installmentsProvider.overrideWith((ref) => Stream.value(const [])),
          installmentTransactionsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          pivaDeadlinesProvider.overrideWithValue(const []),
          pivaTransactionsProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          tagsProvider.overrideWith((ref) => Stream.value(const [])),
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              Account(
                id: 'acc',
                name: 'Revolut',
                balance: 0,
                currency: 'EUR',
                providerName: '',
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: wrap == null ? screen : wrap(screen),
        ),
      ),
    );
    // the skeleton shimmers for as long as the rows have not come
    if (rows == null) {
      await tester.pump(const Duration(milliseconds: 50));
    } else {
      await tester.pumpAndSettle();
    }
  }

  setUp(() {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
    finance = FinanceService(db, 'u');
  });
  tearDown(() async => db.close());

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  // The two of the board, plus a dinner that is settled.
  Future<List<Transaction>> board(WidgetTester tester) async {
    final gino = await put(
      tester,
      'gino',
      -129,
      DateTime(2026, 12, 13),
      description: 'Cena da Gino',
      othersShare: 43,
    );
    final concert = await put(
      tester,
      'concert',
      -258,
      DateTime(2026, 12, 6),
      description: 'Biglietti concerto',
      othersShare: 129,
    );
    final back = await put(
      tester,
      'back',
      86,
      DateTime(2026, 12, 8),
      description: 'Luca',
      reimbursesId: 'concert',
    );
    final pizza = await put(
      tester,
      'pizza',
      -40,
      DateTime(2026, 12, 1),
      description: 'Pizza',
      othersShare: 20,
    );
    final pizzaBack = await put(
      tester,
      'pizzaBack',
      20,
      DateTime(2026, 12, 2),
      description: 'Anna',
      reimbursesId: 'pizza',
    );
    // newest first, as the share watch returns them
    return [gino, concert, pizza, back, pizzaBack];
  }

  group('what is owed', () {
    testWidgets('the total, and a row for each shared expense still open', (
      tester,
    ) async {
      await pump(tester, await board(tester));

      expect(find.text('You are owed'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(InstrumentDisplay.faceKey),
          matching: find.text('86.00'),
        ),
        findsOneWidget,
      );
      expect(find.text('On 2 shared expenses.'), findsOneWidget);
      expect(find.byKey(ReceiveKeys.row('gino')), findsOneWidget);
      expect(find.byKey(ReceiveKeys.row('concert')), findsOneWidget);
      expect(
        find.byKey(ReceiveKeys.row('pizza')),
        findsNothing,
        reason: 'settled: nothing missing',
      );
    });

    testWidgets('each row says what is missing, and what came back', (
      tester,
    ) async {
      await pump(tester, await board(tester));

      expect(find.text('Cena da Gino'), findsOneWidget);
      expect(
        find.text('13 December. 43.00 owed, nothing received.'),
        findsOneWidget,
      );
      expect(find.text('Biglietti concerto'), findsOneWidget);
      expect(
        find.text('6 December. 129.00 owed, 86.00 received.'),
        findsOneWidget,
      );
      // 43.00 is what is missing on each, the figure at the right of the row
      expect(find.text('43.00'), findsNWidgets(2));
    });

    testWidgets('the bar: what came back filled, what is missing an outline', (
      tester,
    ) async {
      await pump(tester, await board(tester));

      List<DecoratedBox> segments(String id) => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byKey(ReceiveKeys.bar(id)),
              matching: find.byType(DecoratedBox),
            ),
          )
          .toList();
      BoxDecoration look(DecoratedBox b) => b.decoration as BoxDecoration;

      // nothing back: one outline, no fill
      final none = segments('gino');
      expect(none, hasLength(1));
      expect(look(none.single).color, isNull);
      expect(look(none.single).border, isNotNull);

      // 86 of 129 back: a filled segment, then the 43 missing as an outline
      final some = segments('concert');
      expect(some, hasLength(2));
      expect(look(some.first).color, isNotNull);
      expect(look(some.last).color, isNull);
      expect(look(some.last).border, isNotNull);
      final filled = tester.getSize(find.byWidget(some.first).first).width;
      final open = tester.getSize(find.byWidget(some.last).first).width;
      expect(filled / (filled + open), closeTo(86 / 129, 0.01));
    });

    testWidgets('a reimbursement surplus is not owed: no row, no total', (
      tester,
    ) async {
      final dinner = await put(
        tester,
        'dinner',
        -100,
        DateTime(2026, 12, 3),
        description: 'Dinner',
        othersShare: 50,
      );
      final back = await put(
        tester,
        'dinnerBack',
        60,
        DateTime(2026, 12, 4),
        description: 'Marco',
        reimbursesId: 'dinner',
      );
      await pump(tester, [dinner, back]);

      expect(find.byKey(ReceiveKeys.row('dinner')), findsNothing);
      expect(find.text('Nothing to receive'), findsOneWidget);
    });

    testWidgets('nothing owed: a zero and a plain sentence, no rows', (
      tester,
    ) async {
      await pump(tester, const []);

      expect(find.text('Nothing to receive'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(InstrumentDisplay.faceKey),
          matching: find.text('0.00'),
        ),
        findsOneWidget,
      );
      expect(find.byType(ReceiveRow), findsNothing);
    });

    testWidgets('before the rows come: dashes, not a zero and not "nothing"', (
      tester,
    ) async {
      await pump(tester, null);

      expect(find.text('Nothing to receive'), findsNothing);
      expect(
        tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).figure,
        isNull,
        reason: 'the display draws dashes for no figure',
      );
      // the sheet has the shape of what is coming, not a blank, not a spinner
      expect(find.byType(SheetSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('one shared expense reads in the singular', (tester) async {
      final rows = await board(tester);
      await pump(tester, [rows.first]);

      expect(find.text('On 1 shared expense.'), findsOneWidget);
    });

    testWidgets('no lamp: what is owed is expected, not a decision', (
      tester,
    ) async {
      await pump(tester, await board(tester));

      final display = tester.widget<InstrumentDisplay>(
        find.byType(InstrumentDisplay),
      );
      expect(display.lamp, isFalse);
    });
  });

  group('a row', () {
    testWidgets('Link attaches a free income, and says so (no Undo)', (
      tester,
    ) async {
      final rows = await board(tester);
      final luca = await put(
        tester,
        'luca',
        43,
        DateTime(2026, 12, 14),
        description: 'Luca, rimborso',
      );
      await pump(tester, rows, window: [...rows, luca]);

      await tap(tester, find.byKey(ReceiveKeys.link('gino')));
      await tap(tester, find.byKey(linkSheetRowKey('luca')));
      await tap(tester, find.byKey(linkSheetButtonKey));

      expect((await row(tester, 'luca')).reimbursesId, 'gino');
      expect(find.text('Reimbursement linked'), findsOneWidget);

      // the way back is the income's own page (Unlink), not a toast key
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('Give up the rest asks first, then drops the share to what '
        'came back', (tester) async {
      await pump(tester, await board(tester));

      await tap(tester, find.byKey(ReceiveKeys.giveUp('concert')));
      expect(find.text('Give up the rest?'), findsOneWidget);
      expect(
        find.text(
          '€43.00 will not come back: it becomes part of your share of '
          'Biglietti concerto.',
        ),
        findsOneWidget,
      );
      expect((await row(tester, 'concert')).othersShare, 129);

      await tap(tester, find.text('Give up'));

      expect((await row(tester, 'concert')).othersShare, 86);
    });

    testWidgets('cancelling the question writes nothing', (tester) async {
      await pump(tester, await board(tester));

      await tap(tester, find.byKey(ReceiveKeys.giveUp('gino')));
      await tap(tester, find.text('Cancel'));

      expect((await row(tester, 'gino')).othersShare, 43);
    });

    testWidgets('touching the row opens the expense on its page', (
      tester,
    ) async {
      await pump(tester, await board(tester));

      await tap(tester, find.byKey(ReceiveKeys.row('concert')));

      expect(find.byType(TransactionDetailScreen), findsOneWidget);
    });
  });

  testWidgets('the back key leaves the screen', (tester) async {
    await pump(
      tester,
      await board(tester),
      wrap: (screen) => Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => screen)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('open'));

    await tap(tester, find.byType(RoundKey));

    expect(find.byType(ToReceiveScreen), findsNothing);
  });
}
