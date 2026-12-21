import 'dart:async';
import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart'
    show
        AccountsCompanion,
        AppDatabase,
        CategoriesCompanion,
        PendingTransaction,
        PendingTransactionsCompanion,
        TransactionsCompanion;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/services/pending_transaction_service.dart';
import 'package:budgetti/core/services/persistence_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/transactions/add_transaction_screen.dart';
import 'package:budgetti/features/transactions/email_inbox_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/features/transactions/widgets/review_card.dart';
import 'package:budgetti/features/transactions/widgets/review_parts.dart'
    show TickStrip;
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

/// The two lists the screen watches, fed by hand: a stream a drift query keeps
/// alive would outlive the test. [refresh] reads the database the way the app's
/// watch would, after something wrote to it.
class _Feed {
  _Feed(this.db);
  final AppDatabase db;
  final _changes = StreamController<void>.broadcast();
  List<PendingTransaction> pending = [];
  List<PendingTransaction> skipped = [];

  Stream<List<PendingTransaction>> of(bool Function() skippedOnes) =>
      Stream.multi((c) {
        c.add(skippedOnes() ? skipped : pending);
        final sub = _changes.stream.listen(
          (_) => c.add(skippedOnes() ? skipped : pending),
        );
        c.onCancel = sub.cancel;
      });

  Future<void> load() async {
    final all = await db.select(db.pendingTransactions).get();
    pending = [
      for (final d in all)
        if (d.status == 'pending') d,
    ];
    skipped = [
      for (final d in all)
        if (d.status == 'skipped') d,
    ];
    _changes.add(null);
  }
}

/// The review inbox as the owner meets it: one draft at a time, a list, and what
/// each state of the board asks. Booking itself is covered against the service
/// in pending_transaction_service_test.dart; here a tap is followed down to the
/// ledger and the draft's status.
void main() {
  setUpAll(() {
    _ensureSqlite();
    loadGeist();
  });

  final currency = NumberFormat.simpleCurrency(name: 'EUR', locale: 'en_US');
  final day = DateTime(2026, 6, 24, 19, 3);
  final now = DateTime(2026, 6, 24, 20);

  Category category(String name) => Category(
    id: 'cat_$name',
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0,
    type: 'expense',
  );

  Account wallet(String id, String name) => Account(
    id: id,
    name: name,
    balance: 0,
    currency: 'EUR',
    providerName: '',
  );

  final revolut = wallet('rev', 'Revolut');
  final widiba = wallet('wid', 'Widiba');
  final paypal = wallet('pay', 'PayPal');

  Future<void> insertDraft(
    AppDatabase db, {
    String id = 'd1',
    String status = 'pending',
    double amount = -10,
    String type = 'expense',
    String source = 'revolut',
    String gmailMessageId = 'x',
    String rawSnippet = '',
    String description = 'Coffee',
    String? suggestedCategory,
    String? duplicateOfId,
    DateTime? receivedAt,
  }) => db
      .into(db.pendingTransactions)
      .insert(
        PendingTransactionsCompanion.insert(
          id: id,
          gmailMessageId: '$gmailMessageId$id',
          source: Value(source),
          rawSnippet: Value(rawSnippet),
          emailSubject: 'Hai pagato',
          emailReceivedAt: receivedAt ?? day,
          parsedAmount: amount,
          parsedDescription: description,
          parsedDate: receivedAt ?? day,
          createdAt: receivedAt ?? day,
          status: Value(status),
          suggestedType: Value(type),
          suggestedCategory: Value(suggestedCategory),
          duplicateOfId: Value(duplicateOfId),
          duplicateScore: Value(duplicateOfId == null ? null : 0.45),
        ),
      );

  late AppDatabase db;
  late _Feed feed;
  late PendingTransactionService service;
  late ProviderContainer container;

  Future<T> real<T>(WidgetTester tester, Future<T> Function() f) async =>
      (await tester.runAsync(f)) as T;

  /// Lets what a tap started finish: the writes run on microtasks, the feed
  /// is pushed what the database now holds, and the screen settles.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await real(tester, feed.load);
    await tester.pumpAndSettle();
  }

  Future<List<Transaction>> booked(WidgetTester tester) async {
    final rows = await real(tester, () => db.select(db.transactions).get());
    return [
      for (final r in rows)
        if (!r.isDeleted)
          Transaction(
            id: r.id,
            accountId: r.accountId ?? '',
            toAccountId: r.toAccountId,
            amount: r.amount,
            date: r.date,
            description: r.description,
            category: r.category,
            type: r.type,
            othersShare: r.othersShare,
            tags: r.tags ?? const [],
          ),
    ];
  }

  Future<String> statusOf(WidgetTester tester, [String id = 'd1']) async {
    final rows = await real(
      tester,
      () => db.select(db.pendingTransactions).get(),
    );
    return rows.singleWhere((d) => d.id == id).status;
  }

  /// [drafts] are inserted before the screen opens. [estimate] answers the
  /// euro estimate of a foreign draft (null = offline).
  Future<void> pumpInbox(
    WidgetTester tester, {
    required Future<void> Function() drafts,
    List<Account>? accounts,
    Future<void> Function()? seed,
    double? estimate,
    List<String> tags = const [],
    Map<String, Object> prefs = const {},
    Size size = const Size(384, 853),
    Widget Function(Widget screen)? wrap,
  }) async {
    tester.view
      ..physicalSize = size * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    final wallets = accounts ?? [revolut, widiba, paypal];
    await real(tester, () async {
      for (final a in wallets) {
        await db
            .into(db.accounts)
            .insert(
              AccountsCompanion.insert(
                id: a.id,
                userId: const Value('u'),
                name: a.name,
              ),
            );
      }
      // The service files a draft under a category that exists.
      for (final name in ['Spesa', 'Treats']) {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: 'cat_$name',
                userId: const Value('u'),
                name: name,
                iconCode: 0,
                colorHex: 0,
                type: 'expense',
              ),
            );
      }
      await seed?.call();
      await drafts();
    });
    await real(tester, feed.load);
    SharedPreferences.setMockInitialValues(prefs);
    final persistence = PersistenceService(
      await SharedPreferences.getInstance(),
    );

    container = ProviderContainer(
      overrides: [
        currencyProvider.overrideWithValue(currency),
        persistenceServiceProvider.overrideWithValue(persistence),
        pendingTransactionServiceProvider.overrideWithValue(service),
        pendingTransactionsProvider.overrideWith((ref) => feed.of(() => false)),
        skippedEmailsProvider.overrideWith((ref) => feed.of(() => true)),
        categoriesProvider.overrideWith(
          (ref) => Stream.value([category('Spesa'), category('Treats')]),
        ),
        accountsProvider.overrideWith((ref) => Stream.value(wallets)),
        financeServiceProvider.overrideWithValue(FinanceService(db, 'u')),
        transactionsProvider(
          null,
        ).overrideWith((ref) => Stream.value(<Transaction>[])),
        tagsProvider.overrideWith(
          (ref) => Stream.value([
            for (final name in tags)
              Tag(id: 'tag_$name', userId: 'u', name: name, colorHex: 0),
          ]),
        ),
        installmentsProvider.overrideWith(
          (ref) => Stream.value(<Installment>[]),
        ),
        euroEstimatorProvider.overrideWithValue(
          (amount, code) async => estimate,
        ),
      ],
    );
    addTearDown(container.dispose);

    final screen = Consumer(
      builder: (context, ref, _) {
        ref.watch(accountsProvider);
        return EmailInboxScreen(now: now);
      },
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: wrap == null ? screen : wrap(screen),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await settle(tester);
  }

  /// A card's lamp is lit when a dot is drawn: a calm one is the count alone.
  bool lampOn(WidgetTester tester) => find
      .descendant(
        of: find.byKey(InstrumentDisplay.faceKey),
        matching: find.byType(Lamp),
      )
      .evaluate()
      .any((e) => (e.widget as Lamp).on);

  setUp(() {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    feed = _Feed(db);
    service = PendingTransactionService(db, FinanceService(db, 'u'));
  });

  group('a draft ready to book', () {
    Future<void> pumpReady(
      WidgetTester tester, {
      String rawSnippet = 'Revolut ⟂ Hai pagato 10,00 € presso Coffee',
      String? suggestedCategory = 'Spesa',
    }) => pumpInbox(
      tester,
      drafts: () => insertDraft(
        db,
        rawSnippet: rawSnippet,
        gmailMessageId: 'rev_',
        suggestedCategory: suggestedCategory,
      ),
    );

    testWidgets('the display says what, how much, where it came from and the '
        'message itself', (tester) async {
      await pumpReady(tester);

      expect(find.text('Revolut, today at 19:03'), findsOneWidget);
      expect(find.text('−10.00'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('«Hai pagato 10,00 € presso Coffee»'), findsOneWidget);
      expect(find.text('1 of 1'), findsOneWidget);
    });

    testWidgets('its lamp is dark: one touch books it', (tester) async {
      await pumpReady(tester);

      expect(lampOn(tester), isFalse);
    });

    testWidgets('the four tiles read what the draft will be filed as', (
      tester,
    ) async {
      await pumpReady(tester);

      for (final k in [
        ReviewKeys.category,
        ReviewKeys.account,
        ReviewKeys.date,
        ReviewKeys.split,
      ]) {
        expect(find.byKey(k), findsOneWidget);
      }
      expect(find.text('Category, suggested'), findsOneWidget);
      expect(find.text('Spesa'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(ReviewKeys.account),
          matching: find.text('Revolut'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(ReviewKeys.date),
          matching: find.text('Today'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(ReviewKeys.split),
          matching: find.text('No'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('with nothing suggested the category tile is still there to '
        'touch', (tester) async {
      await pumpReady(tester, suggestedCategory: null);

      expect(find.text('Category'), findsOneWidget);
      expect(find.text('None'), findsWidgets);
    });

    testWidgets('Approve books it on the account of its source and says so', (
      tester,
    ) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.approve));

      final tx = (await booked(tester)).single;
      expect(
        (tx.amount, tx.accountId, tx.description, tx.category),
        (-10.0, 'rev', 'Coffee', 'Spesa'),
      );
      expect(await statusOf(tester), 'approved');
      expect(find.text('Coffee booked'), findsOneWidget);
    });

    testWidgets('Undo takes it out of the ledger and the draft is back', (
      tester,
    ) async {
      await pumpReady(tester);
      await tap(tester, find.byKey(ReviewKeys.approve));

      await tap(tester, find.text('Undo'));

      expect(await booked(tester), isEmpty);
      expect(await statusOf(tester), 'pending');
      expect(find.text('Coffee'), findsOneWidget);
    });

    testWidgets('Ignore drops it, and Undo brings it back', (tester) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.ignore));
      expect(await statusOf(tester), 'rejected');
      expect(find.text('Coffee ignored'), findsOneWidget);

      await tap(tester, find.text('Undo'));
      expect(await statusOf(tester), 'pending');
    });

    testWidgets('the category tile opens the picker of Aggiungi; the pick is '
        'what it is filed under', (tester) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.category));
      expect(find.byType(CategoryPanel), findsOneWidget);
      await tap(tester, find.byKey(CategoryPanel.cellKey('Treats')));

      expect(find.byType(CategoryPanel), findsNothing);
      await tap(tester, find.byKey(ReviewKeys.approve));
      expect((await booked(tester)).single.category, 'Treats');
    });

    testWidgets('a credit has no Dividi tile: there is nothing to share', (
      tester,
    ) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(
          db,
          amount: 43,
          type: 'income',
          source: 'paypal',
          description: 'Luca, rimborso',
        ),
      );

      expect(find.byKey(ReviewKeys.date), findsOneWidget);
      expect(find.byKey(ReviewKeys.split), findsNothing);
    });

    testWidgets('the account tile files it on another account', (tester) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.account));
      expect(find.byType(AccountPanel), findsOneWidget);
      await tap(tester, find.byKey(AccountPanel.rowKey('pay')));

      await tap(tester, find.byKey(ReviewKeys.approve));
      expect((await booked(tester)).single.accountId, 'pay');
    });

    testWidgets('the date tile opens the wheel; a day left as it was is the '
        'draft\'s own', (tester) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.date));
      expect(find.byType(DatePanel), findsOneWidget);
      await tap(tester, find.byKey(DatePanel.doneKey));

      await tap(tester, find.byKey(ReviewKeys.approve));
      expect((await booked(tester)).single.date, day);
    });

    testWidgets('the split tile shares it: what the others owe is booked', (
      tester,
    ) async {
      await pumpReady(tester);

      await tap(tester, find.byKey(ReviewKeys.split));
      expect(find.byType(SplitPanel), findsOneWidget);
      await tap(tester, find.byKey(SplitPanel.allKey));
      await tap(tester, find.byKey(SplitPanel.doneKey));
      expect(
        find.descendant(
          of: find.byKey(ReviewKeys.split),
          matching: find.text('All'),
        ),
        findsOneWidget,
      );

      await tap(tester, find.byKey(ReviewKeys.approve));
      final tx = (await booked(tester)).single;
      expect((tx.amount, tx.othersShare), (-10.0, 10.0));
    });

    testWidgets(
      'a draft that matches no account asks which one before it books',
      (tester) async {
        await pumpInbox(
          tester,
          accounts: [widiba],
          drafts: () =>
              insertDraft(db, rawSnippet: 'Revolut ⟂ Hai pagato 10 €'),
        );

        await tap(tester, find.byKey(ReviewKeys.approve));

        expect(find.byType(AccountPanel), findsOneWidget);
        expect(await booked(tester), isEmpty);
        await tap(tester, find.byKey(AccountPanel.rowKey('wid')));
        await tap(tester, find.byKey(ReviewKeys.approve));
        expect((await booked(tester)).single.accountId, 'wid');
      },
    );

    testWidgets('a finger across the card decides nothing: only the keys do', (
      tester,
    ) async {
      await pumpReady(tester);

      await tester.drag(find.byKey(ReviewKeys.card), const Offset(300, 0));
      await tester.drag(find.byKey(ReviewKeys.card), const Offset(-300, 0));
      await settle(tester);

      expect(await statusOf(tester), 'pending');
      expect(tester.getTopLeft(find.byKey(ReviewKeys.card)).dx, 14);
    });

    testWidgets('a long message is cut at two lines', (tester) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(
          db,
          gmailMessageId: 'rev_',
          rawSnippet: 'Revolut ⟂ ${'lungo ' * 80}',
        ),
      );

      final quote = tester.widget<Text>(find.textContaining('«lungo'));
      expect((quote.maxLines, quote.overflow), (2, TextOverflow.ellipsis));
    });

    testWidgets('a statement row and a Widiba draft quote nothing', (
      tester,
    ) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(
          db,
          source: 'widiba',
          rawSnippet: 'Ciao Matteo, hai ricevuto',
        ),
      );

      expect(find.textContaining('Ciao Matteo'), findsNothing);
    });

    testWidgets('the buttons fit a narrow phone', (tester) async {
      await pumpInbox(
        tester,
        size: const Size(320, 640),
        drafts: () => insertDraft(db, suggestedCategory: 'Spesa'),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(ReviewKeys.approve), findsOneWidget);
    });
  });

  group('a draft that may already be in the account', () {
    Future<void> pumpFlagged(
      WidgetTester tester, {
      String twinName = 'Vega Carburante',
      double twinAmount = -10,
      DateTime? twinDate,
      String? toAccountId,
      String type = 'expense',
      double amount = -10,
    }) => pumpInbox(
      tester,
      drafts: () => insertDraft(
        db,
        amount: amount,
        type: amount > 0 ? 'income' : 'expense',
        description: 'Vega Carburanti',
        duplicateOfId: 'tr',
      ),
      seed: () => db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: 'tr',
              accountId: const Value('rev'),
              toAccountId: Value(toAccountId),
              amount: twinAmount,
              description: twinName,
              category: 'Dining',
              type: Value(type),
              date: twinDate ?? DateTime(2026, 6, 23, 9),
            ),
          ),
    );

    testWidgets('its lamp is lit and the caption says what the dot means', (
      tester,
    ) async {
      await pumpFlagged(tester);

      expect(lampOn(tester), isTrue);
      expect(
        find.text(
          'It may already be in the account. The dot marks what differs.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the table sets the message against the account, row by row', (
      tester,
    ) async {
      await pumpFlagged(tester);

      expect(find.text('From the message'), findsOneWidget);
      expect(find.text('Already in the account'), findsOneWidget);
      expect(find.text('Vega Carburanti'), findsWidgets);
      expect(find.text('Vega Carburante'), findsOneWidget);
      expect(find.text('24 Jun'), findsOneWidget);
      expect(find.text('23 Jun'), findsOneWidget);
    });

    testWidgets('a dot beside the rows that differ, and only those', (
      tester,
    ) async {
      await pumpFlagged(tester);

      // The name and the day differ; the amount and the account do not.
      expect(find.byKey(ReviewKeys.differs('name')), findsOneWidget);
      expect(find.byKey(ReviewKeys.differs('date')), findsOneWidget);
      expect(find.byKey(ReviewKeys.differs('amount')), findsNothing);
      expect(find.byKey(ReviewKeys.differs('account')), findsNothing);
    });

    testWidgets('a transfer twin names both accounts and shows no sign', (
      tester,
    ) async {
      await pumpFlagged(
        tester,
        type: 'transfer',
        toAccountId: 'wid',
        twinAmount: 10,
      );

      expect(find.text('Revolut → Widiba'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('"No, it\'s different" lifts the flag and the draft is an '
        'ordinary one', (tester) async {
      await pumpFlagged(tester);

      await tap(tester, find.byKey(ReviewKeys.different));

      final d = (await real(
        tester,
        () => db.select(db.pendingTransactions).get(),
      )).single;
      expect(
        (d.duplicateOfId, d.duplicateDismissed, d.status),
        (null, true, 'pending'),
      );
      expect(lampOn(tester), isFalse);
      expect(find.byKey(ReviewKeys.approve), findsOneWidget);
    });

    testWidgets('"Yes, it\'s the same" drops the draft', (tester) async {
      await pumpFlagged(tester);

      await tap(tester, find.byKey(ReviewKeys.same));

      expect(await statusOf(tester), 'rejected');
    });

    testWidgets('the note says what Yes keeps', (tester) async {
      await pumpFlagged(tester);

      expect(
        find.text(
          '“Yes” drops the draft and keeps the transaction you already have.',
        ),
        findsOneWidget,
      );
    });
  });

  group('a bank transfer that does not say which way the money went', () {
    Future<void> pumpUndecided(WidgetTester tester) => pumpInbox(
      tester,
      drafts: () => insertDraft(
        db,
        amount: -500,
        type: 'undecided',
        source: 'widiba',
        description: 'Bonifico SEPA',
      ),
    );

    testWidgets(
      'lamp lit, a caption and two big choices, no category or tiles',
      (tester) async {
        await pumpUndecided(tester);

        expect(lampOn(tester), isTrue);
        expect(
          find.text(
            "The message doesn't say whether the money left or was only moved.",
          ),
          findsOneWidget,
        );
        expect(find.byKey(ReviewKeys.kindExpense), findsOneWidget);
        expect(find.byKey(ReviewKeys.kindTransfer), findsOneWidget);
        expect(find.byKey(ReviewKeys.category), findsNothing);
      },
    );

    testWidgets('Approve waits for a choice', (tester) async {
      await pumpUndecided(tester);

      await tap(tester, find.byKey(ReviewKeys.approve));

      expect(await booked(tester), isEmpty);
    });

    testWidgets('"An expense" books it out of the account', (tester) async {
      await pumpUndecided(tester);

      await tap(tester, find.byKey(ReviewKeys.kindExpense));
      await tap(tester, find.byKey(ReviewKeys.approve));

      final tx = (await booked(tester)).single;
      expect((tx.type, tx.amount, tx.accountId), ('expense', -500.0, 'wid'));
    });

    testWidgets('with no account for its source, Approve asks for one instead '
        'of doing nothing', (tester) async {
      await pumpInbox(
        tester,
        accounts: [revolut],
        drafts: () => insertDraft(
          db,
          amount: -500,
          type: 'undecided',
          source: 'widiba',
          description: 'Bonifico SEPA',
        ),
      );

      await tap(tester, find.byKey(ReviewKeys.kindExpense));
      await tap(tester, find.byKey(ReviewKeys.approve));
      expect(find.byType(AccountPanel), findsOneWidget);
      expect(await booked(tester), isEmpty);

      await tap(tester, find.byKey(AccountPanel.rowKey('rev')));
      expect(find.byType(AccountPanel), findsNothing);
      await tap(tester, find.byKey(ReviewKeys.approve));
      expect((await booked(tester)).single.accountId, 'rev');
    });

    testWidgets('"A transfer" asks to which of the other accounts, and the '
        'button says what it will do', (tester) async {
      await pumpUndecided(tester);

      await tap(tester, find.byKey(ReviewKeys.kindTransfer));

      expect(find.text('To which account'), findsOneWidget);
      expect(find.byKey(ReviewKeys.destination('rev')), findsOneWidget);
      expect(find.byKey(ReviewKeys.destination('pay')), findsOneWidget);
      // Not the account it leaves from: that would move nothing.
      expect(find.byKey(ReviewKeys.destination('wid')), findsNothing);
      // Side by side, as the board draws them, not a full-width bar each.
      expect(
        tester.getTopLeft(find.byKey(ReviewKeys.destination('pay'))).dy,
        tester.getTopLeft(find.byKey(ReviewKeys.destination('rev'))).dy,
      );
      expect(find.text('Approve transfer'), findsOneWidget);
      await tap(tester, find.byKey(ReviewKeys.approve));
      expect(await booked(tester), isEmpty, reason: 'no destination yet');

      await tap(tester, find.byKey(ReviewKeys.destination('rev')));
      await tap(tester, find.byKey(ReviewKeys.approve));

      final tx = (await booked(tester)).single;
      expect(
        (tx.type, tx.accountId, tx.toAccountId, tx.amount),
        ('transfer', 'wid', 'rev', 500.0),
      );
    });

    testWidgets('going back to "An expense" drops the destination', (
      tester,
    ) async {
      await pumpUndecided(tester);

      await tap(tester, find.byKey(ReviewKeys.kindTransfer));
      await tap(tester, find.byKey(ReviewKeys.destination('rev')));
      await tap(tester, find.byKey(ReviewKeys.kindExpense));

      expect(find.text('To which account'), findsNothing);
      expect(find.text('Approve'), findsOneWidget);
    });

    testWidgets('a booked transfer has no Undo: it may have taken over an '
        'income', (tester) async {
      await pumpUndecided(tester);
      await tap(tester, find.byKey(ReviewKeys.kindTransfer));
      await tap(tester, find.byKey(ReviewKeys.destination('rev')));

      await tap(tester, find.byKey(ReviewKeys.approve));

      expect(find.text('Undo'), findsNothing);
    });
  });

  group('a draft in a foreign currency', () {
    const steam = 'Steam · 12,50 USD';

    Future<void> pumpForeign(WidgetTester tester, {double? estimate = 11.43}) =>
        pumpInbox(
          tester,
          estimate: estimate,
          drafts: () => insertDraft(
            db,
            amount: -12.5,
            description: steam,
            rawSnippet: 'Revolut ⟂ Hai pagato 12,50 USD presso Steam',
          ),
        );

    Finder figure(String text) => find.descendant(
      of: find.byKey(InstrumentDisplay.faceKey),
      matching: find.text(text),
    );

    testWidgets('the display opens on the euro estimate, with the original '
        'beside it', (tester) async {
      await pumpForeign(tester);

      expect(lampOn(tester), isTrue);
      expect(figure('11.43'), findsOneWidget);
      expect(find.text('Steam'), findsOneWidget);
      expect(
        find.text(
          'That is 12,50 USD at today’s ECB rate. Correct it if the charge differs.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(InstrumentDisplay.caretKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the keypad corrects it and Approve books what was typed', (
      tester,
    ) async {
      await pumpForeign(tester);

      for (var i = 0; i < 5; i++) {
        await tap(tester, find.byKey(Keypad.keyOf('back')));
      }
      await tap(tester, find.byKey(Keypad.keyOf('9')));
      await tap(tester, find.byKey(Keypad.keyOf('.')));
      await tap(tester, find.byKey(Keypad.keyOf('5')));
      expect(figure('9.5'), findsOneWidget);
      await tap(tester, find.byKey(Keypad.keyOf('save')));

      final tx = (await booked(tester)).single;
      expect((tx.amount, tx.description), (-9.5, steam));
      expect(await statusOf(tester), 'approved');
    });

    testWidgets('with no account for its source, Approva opens the account '
        'list; the keypad comes back once one is chosen', (tester) async {
      await pumpInbox(
        tester,
        accounts: [widiba],
        estimate: 11.43,
        drafts: () => insertDraft(
          db,
          amount: -12.5,
          description: steam,
          rawSnippet: 'Revolut ⟂ Hai pagato 12,50 USD presso Steam',
        ),
      );

      await tap(tester, find.byKey(Keypad.keyOf('save')));
      expect(find.byType(AccountPanel), findsOneWidget);
      expect(find.byKey(Keypad.keyOf('save')), findsNothing);
      expect(await booked(tester), isEmpty);

      await tap(tester, find.byKey(AccountPanel.rowKey('wid')));
      await tap(tester, find.byKey(Keypad.keyOf('save')));
      final tx = (await booked(tester)).single;
      expect((tx.amount, tx.accountId), (-11.43, 'wid'));
    });

    testWidgets('its scan slot is Ignore', (tester) async {
      await pumpForeign(tester);

      await tap(tester, find.byKey(Keypad.keyOf('scan')));

      expect(await statusOf(tester), 'rejected');
    });

    testWidgets('offline there is no estimate: it asks for the amount', (
      tester,
    ) async {
      await pumpForeign(tester, estimate: null);

      expect(
        find.text('Type the amount in euros. The original is 12,50 USD.'),
        findsOneWidget,
      );
      await tap(tester, find.byKey(Keypad.keyOf('save')));
      expect(await booked(tester), isEmpty);
      expect(find.text('The amount in euros is needed.'), findsOneWidget);
    });
  });

  group('a message that could not be read', () {
    const text = 'PayPal ⟂ Abbiamo aggiornato l’importo del tuo pagamento.';

    Future<void> pumpUnread(WidgetTester tester, {String source = 'paypal'}) =>
        pumpInbox(
          tester,
          drafts: () => insertDraft(
            db,
            status: 'skipped',
            amount: 0,
            type: 'undecided',
            source: source,
            description: 'PayPal',
            rawSnippet: text,
          ),
        );

    testWidgets('it says so, plainly, and that nothing is lost', (
      tester,
    ) async {
      await pumpUnread(tester);

      expect(lampOn(tester), isTrue);
      expect(find.text("I couldn't read it"), findsOneWidget);
      expect(find.text('Notification with no readable amount'), findsOneWidget);
      expect(
        find.text('It stays here until you decide: nothing is lost.'),
        findsOneWidget,
      );
    });

    testWidgets('an e-mail is an e-mail, not a notification', (tester) async {
      await pumpUnread(tester, source: 'widiba');

      expect(find.text('Email with no readable amount'), findsOneWidget);
    });

    testWidgets('the received text is there to read and to select', (
      tester,
    ) async {
      await pumpUnread(tester);

      expect(find.text('Text received'), findsOneWidget);
      final shown = tester.widget<SelectableText>(find.byType(SelectableText));
      expect(shown.data, text.replaceAll(' ⟂ ', ' · '));
    });

    testWidgets('Copy puts the text on the clipboard', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpUnread(tester);

      await tap(tester, find.byKey(ReviewKeys.copy));

      expect(copied, text.replaceAll(' ⟂ ', ' · '));
    });

    testWidgets('"Fill in by hand" opens Aggiungi on the message, no amount', (
      tester,
    ) async {
      await pumpUnread(tester);

      await tap(tester, find.byKey(ReviewKeys.fill));

      expect(find.byType(AddTransactionScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.displayKey),
          matching: find.text('––.––'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Ignore drops it, and Undo puts it back as unread', (
      tester,
    ) async {
      await pumpUnread(tester);

      await tap(tester, find.byKey(ReviewKeys.ignore));
      expect(await statusOf(tester), 'rejected');

      await tap(tester, find.text('Undo'));
      expect(await statusOf(tester), 'skipped');
    });
  });

  group('the list', () {
    Future<void> pumpMixed(WidgetTester tester) => pumpInbox(
      tester,
      drafts: () async {
        await insertDraft(db, id: 'a', description: 'Esselunga', amount: -54.2);
        await insertDraft(
          db,
          id: 'b',
          description: 'Luca, rimborso',
          amount: 43,
          type: 'income',
          source: 'paypal',
          receivedAt: DateTime(2026, 6, 23, 10),
        );
        await insertDraft(
          db,
          id: 'c',
          description: 'Bonifico SEPA',
          amount: -500,
          type: 'undecided',
          source: 'widiba',
          receivedAt: DateTime(2026, 6, 20, 10),
        );
        await insertDraft(
          db,
          id: 'd',
          description: 'Steam · 12,50 USD',
          amount: -12.5,
          receivedAt: DateTime(2026, 6, 19, 10),
        );
        await insertDraft(
          db,
          id: 'e',
          status: 'skipped',
          amount: 0,
          type: 'undecided',
          source: 'paypal',
          description: 'PayPal',
          rawSnippet: 'PayPal ⟂ Pagamento aggiornato',
          receivedAt: DateTime(2026, 6, 18, 10),
        );
      },
    );

    testWidgets('the key at the head turns the cards into a list', (
      tester,
    ) async {
      await pumpMixed(tester);
      expect(find.byKey(ReviewKeys.row('a')), findsNothing);

      await tap(tester, find.byKey(ReviewKeys.toggle));

      expect(find.byKey(ReviewKeys.row('a')), findsOneWidget);
      expect(find.text('One at a time'), findsOneWidget);
      expect(find.text('List'), findsOneWidget);
    });

    testWidgets('each row says what it is and what it needs', (tester) async {
      await pumpMixed(tester);
      await tap(tester, find.byKey(ReviewKeys.toggle));

      expect(find.text('Revolut, today'), findsOneWidget);
      expect(find.text('PayPal, yesterday'), findsOneWidget);
      expect(find.text('Expense or transfer?'), findsOneWidget);
      expect(find.text('Amount in euros to confirm'), findsOneWidget);
      expect(find.text("I couldn't read it"), findsOneWidget);
      expect(find.text('PayPal notification'), findsOneWidget);
      expect(find.text('−54.20'), findsOneWidget);
      expect(find.text('12,50 \$'), findsOneWidget);
    });

    testWidgets('the ready ones have a key that books them at once', (
      tester,
    ) async {
      await pumpMixed(tester);
      await tap(tester, find.byKey(ReviewKeys.toggle));

      expect(find.byKey(ReviewKeys.rowApprove('a')), findsOneWidget);
      expect(find.byKey(ReviewKeys.rowApprove('c')), findsNothing);
      await tap(tester, find.byKey(ReviewKeys.rowApprove('a')));

      expect((await booked(tester)).single.description, 'Esselunga');
      expect(find.text('Esselunga booked'), findsOneWidget);
    });

    testWidgets('"Approve the 2 ready ones" books them and no other', (
      tester,
    ) async {
      await pumpMixed(tester);
      await tap(tester, find.byKey(ReviewKeys.toggle));

      await tap(tester, find.text('Approve the 2 ready ones'));

      expect(
        {for (final t in await booked(tester)) t.description},
        {'Esselunga', 'Luca, rimborso'},
      );
      expect(find.text('2 booked'), findsOneWidget);
      // The three that ask something are still there.
      expect(find.byKey(ReviewKeys.row('c')), findsOneWidget);
      expect(find.text('Approve the 2 ready ones'), findsNothing);
    });

    testWidgets('Undo takes the lot back', (tester) async {
      await pumpMixed(tester);
      await tap(tester, find.byKey(ReviewKeys.toggle));
      await tap(tester, find.text('Approve the 2 ready ones'));

      await tap(tester, find.text('Undo'));

      expect(await booked(tester), isEmpty);
      expect(await statusOf(tester, 'a'), 'pending');
      expect(await statusOf(tester, 'b'), 'pending');
    });

    testWidgets('a row opens its card', (tester) async {
      await pumpMixed(tester);
      await tap(tester, find.byKey(ReviewKeys.toggle));

      await tap(tester, find.byKey(ReviewKeys.row('c')));

      expect(find.byKey(ReviewKeys.kindExpense), findsOneWidget);
      expect(find.text('3 of 5'), findsOneWidget);
    });

    testWidgets('with no draft ready there is no bulk key', (tester) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(db, type: 'undecided', source: 'widiba'),
      );
      await tap(tester, find.byKey(ReviewKeys.toggle));

      expect(find.byKey(ReviewKeys.approveReady), findsNothing);
      // The sheet runs to the bottom edge across the whole width, with or
      // without the key (a footer that shrank to its padding left a stub).
      expect(tester.getSize(find.byKey(ReviewKeys.listFoot)).width, 384);
    });
  });

  group('the foot and the gesture bar', () {
    // A phone with the gesture bar: 24 dp of inset under the screen.
    Future<void> pumpWithInset(WidgetTester tester, {double inset = 24}) async {
      await pumpInbox(tester, drafts: () => insertDraft(db));
      tester.view.viewPadding = FakeViewPadding(bottom: inset * 2.8125);
      tester.view.padding = FakeViewPadding(bottom: inset * 2.8125);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetPadding);
      await tester.pump();
    }

    testWidgets('Ignore and Approve stand above the inset, not in it', (
      tester,
    ) async {
      await pumpWithInset(tester);

      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      for (final key in [ReviewKeys.ignore, ReviewKeys.approve]) {
        expect(
          screen - tester.getRect(find.byKey(key)).bottom,
          greaterThanOrEqualTo(24),
          reason: '$key must clear the gesture bar',
        );
      }
    });

    for (final inset in [0.0, 24.0, 48.0]) {
      testWidgets('a toast stands 14 over the buttons, inset $inset', (
        tester,
      ) async {
        await pumpWithInset(tester, inset: inset);
        final buttonsTop = tester.getRect(find.byKey(ReviewKeys.ignore)).top;

        await tap(tester, find.byKey(ReviewKeys.approve));
        await tester.pump(const Duration(milliseconds: 600));

        final pill = find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(Material),
        );
        expect(
          buttonsTop - tester.getRect(pill.first).bottom,
          closeTo(14, 0.5),
        );
      });
    }
  });

  group('where the draft stands in the queue', () {
    testWidgets(
      'the count is on the display, where the lamp is, and no ticks',
      (tester) async {
        await pumpInbox(
          tester,
          drafts: () async {
            await insertDraft(db, id: 'a');
            await insertDraft(
              db,
              id: 'b',
              receivedAt: DateTime(2026, 6, 23, 10),
            );
            await insertDraft(
              db,
              id: 'c',
              receivedAt: DateTime(2026, 6, 22, 10),
            );
          },
        );

        final count = find.text('1 of 3');
        final label = find.textContaining('Revolut,');
        final card = tester.getRect(find.byKey(ReviewKeys.card));
        expect(count, findsOneWidget);
        expect(find.byType(TickStrip), findsNothing);
        expect(
          find.byType(Lamp),
          findsNothing,
          reason: 'calm: the count, no dot',
        );
        // one line with the source and the day, the count at its end
        expect(
          tester.getCenter(count).dy,
          closeTo(tester.getCenter(label).dy, 0.5),
        );
        expect(tester.getRect(count).right, closeTo(card.right - 22, 0.5));
      },
    );

    testWidgets('a draft that asks something keeps its lamp beside the count', (
      tester,
    ) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(db, type: 'undecided', source: 'widiba'),
      );

      final count = tester.getRect(find.text('1 of 1'));
      final card = tester.getRect(find.byKey(ReviewKeys.card));
      expect(count.right, lessThan(card.right - 22 - 8));
      expect(find.byType(Lamp), findsOneWidget);
    });

    testWidgets('deciding one moves to the next', (tester) async {
      await pumpInbox(
        tester,
        drafts: () async {
          await insertDraft(db, id: 'a', description: 'Uno');
          await insertDraft(
            db,
            id: 'b',
            description: 'Due',
            receivedAt: DateTime(2026, 6, 23, 10),
          );
        },
      );

      await tap(tester, find.byKey(ReviewKeys.ignore));

      expect(find.text('Due'), findsOneWidget);
      expect(find.text('1 of 1'), findsOneWidget);
    });

    Future<void> pumpThree(WidgetTester tester) => pumpInbox(
      tester,
      drafts: () async {
        await insertDraft(db, id: 'a', description: 'Uno');
        await insertDraft(
          db,
          id: 'b',
          description: 'Due',
          receivedAt: DateTime(2026, 6, 23, 10),
        );
        await insertDraft(
          db,
          id: 'c',
          description: 'Tre',
          receivedAt: DateTime(2026, 6, 22, 10),
        );
      },
    );

    Future<void> swipe(WidgetTester tester, double dx) async {
      await tester.fling(find.byKey(ReviewKeys.card), Offset(dx, 0), 1500);
      await settle(tester);
    }

    testWidgets('a finger across the card turns to the next draft and back, '
        'and decides nothing', (tester) async {
      await pumpThree(tester);
      expect(find.text('Uno'), findsOneWidget);

      await swipe(tester, -300);
      expect(find.text('2 of 3'), findsOneWidget);
      expect(find.text('Due'), findsOneWidget);
      expect(find.text('Uno'), findsNothing);

      await swipe(tester, -300);
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('Tre'), findsOneWidget);

      await swipe(tester, 300);
      expect(find.text('2 of 3'), findsOneWidget);
      expect(find.text('Due'), findsOneWidget);

      for (final id in ['a', 'b', 'c']) {
        expect(await statusOf(tester, id), 'pending');
      }
      expect(await booked(tester), isEmpty);
    });

    testWidgets('the first card does not turn back and the last does not turn '
        'on', (tester) async {
      await pumpThree(tester);

      await swipe(tester, 300);
      expect(find.text('1 of 3'), findsOneWidget);

      await swipe(tester, -300);
      await swipe(tester, -300);
      await swipe(tester, -300);
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('Tre'), findsOneWidget);
    });

    testWidgets('the card turned to is the one that is decided', (
      tester,
    ) async {
      await pumpThree(tester);
      await swipe(tester, -300);

      await tap(tester, find.byKey(ReviewKeys.ignore));

      expect(await statusOf(tester, 'b'), 'rejected');
      expect(await statusOf(tester, 'a'), 'pending');
      expect(find.text('Tre'), findsOneWidget);
      expect(find.text('2 of 2'), findsOneWidget);
    });

    testWidgets('a draft that arrives ahead does not take the card away', (
      tester,
    ) async {
      await pumpThree(tester);
      await swipe(tester, -300);

      await real(
        tester,
        () =>
            insertDraft(db, id: 'n', description: 'Nuovo', gmailMessageId: 'n'),
      );
      await real(tester, feed.load);
      feed.pending = [
        feed.pending.singleWhere((d) => d.id == 'n'),
        ...feed.pending.where((d) => d.id != 'n'),
      ];
      feed._changes.add(null);
      await tester.pumpAndSettle();

      expect(find.text('Due'), findsOneWidget);
      expect(find.text('Nuovo'), findsNothing);
      expect(find.text('3 of 4'), findsOneWidget);
    });

    testWidgets('an open dial keeps the card where it is', (tester) async {
      await pumpThree(tester);
      await tap(tester, find.byKey(ReviewKeys.date));
      expect(find.byType(DatePanel), findsOneWidget);

      await swipe(tester, -300);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.byType(DatePanel), findsOneWidget);

      await tap(tester, find.byKey(DatePanel.doneKey));
      await swipe(tester, -300);
      expect(find.text('2 of 3'), findsOneWidget);
    });
  });

  group('nothing left to review', () {
    Future<void> pumpEmpty(
      WidgetTester tester, {
      Map<String, Object> prefs = const {},
      Widget Function(Widget)? wrap,
    }) => pumpInbox(tester, drafts: () async {}, prefs: prefs, wrap: wrap);

    testWidgets('a zero, a lamp that is out and a calm sentence', (
      tester,
    ) async {
      await pumpEmpty(tester);

      expect(find.text('Nothing to review'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(lampOn(tester), isFalse);
      expect(find.text('Nothing is left waiting.'), findsOneWidget);
      expect(find.text('All seen'), findsOneWidget);
    });

    testWidgets('it says where the drafts come from, and which are on', (
      tester,
    ) async {
      await pumpEmpty(
        tester,
        prefs: {'email_sync_enabled': true, 'revolut_sync_enabled': true},
      );

      expect(find.text('Where I read from'), findsOneWidget);
      for (final row in [
        ('Widiba emails', 'on'),
        ('Revolut notifications', 'on'),
        ('PayPal notifications', 'off'),
      ]) {
        expect(find.text(row.$1), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(ReviewKeys.source(row.$1)),
            matching: find.text(row.$2),
          ),
          findsOneWidget,
          reason: row.$1,
        );
      }
    });

    testWidgets('Back to home leaves the screen', (tester) async {
      await pumpEmpty(
        tester,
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

      await tap(tester, find.byKey(ReviewKeys.backHome));

      expect(find.byType(EmailInboxScreen), findsNothing);
    });

    // The messenger belongs to the whole app: a toast left on it shows up over
    // the next screen, with an Annulla that no longer has a screen to go to.
    testWidgets('a toast does not outlive the screen', (tester) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(db),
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
      await tap(tester, find.byKey(ReviewKeys.ignore));
      expect(find.byType(SnackBar), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('the day\'s tally counts what was booked and ignored here', (
      tester,
    ) async {
      await pumpInbox(
        tester,
        drafts: () async {
          await insertDraft(db, id: 'a', description: 'Uno');
          await insertDraft(
            db,
            id: 'b',
            description: 'Due',
            receivedAt: DateTime(2026, 6, 23, 10),
          );
        },
      );

      await tap(tester, find.byKey(ReviewKeys.approve));
      await tap(tester, find.byKey(ReviewKeys.ignore));

      expect(
        find.text('Today you booked 1 transaction and ignored 1.'),
        findsOneWidget,
      );
    });

    testWidgets('an Undo takes the tally back too', (tester) async {
      await pumpInbox(
        tester,
        drafts: () => insertDraft(db, id: 'a', description: 'Uno'),
      );
      await tap(tester, find.byKey(ReviewKeys.approve));

      await tap(tester, find.text('Undo'));

      expect(find.text('Nothing to review'), findsNothing);
      await tap(tester, find.byKey(ReviewKeys.ignore));
      expect(
        find.text('Today you booked 0 transactions and ignored 1.'),
        findsOneWidget,
      );
    });
  });

  group('tags on the card', () {
    const mine = ['Work', 'Holiday', 'Gift'];

    Finder cell(String name) => find.byKey(TagPanel.cellKey(name));

    bool on(WidgetTester tester, String name) =>
        tester
            .widget<Semantics>(
              find
                  .descendant(of: cell(name), matching: find.byType(Semantics))
                  .first,
            )
            .properties
            .selected ??
        false;

    Finder tile(String value) => find.descendant(
      of: find.byKey(ReviewKeys.tags),
      matching: find.text(value),
    );

    /// Opens the tile, touches [names] and closes with "Done".
    Future<void> choose(WidgetTester tester, List<String> names) async {
      await tap(tester, find.byKey(ReviewKeys.tags));
      for (final name in names) {
        await tap(tester, cell(name));
      }
      await tap(tester, find.byKey(TagPanel.doneKey));
    }

    Future<void> pumpTagged(
      WidgetTester tester, {
      List<String> tags = mine,
      double amount = -10,
      String type = 'expense',
      String source = 'revolut',
      String description = 'Coffee',
      double? estimate,
    }) => pumpInbox(
      tester,
      tags: tags,
      estimate: estimate,
      drafts: () => insertDraft(
        db,
        amount: amount,
        type: type,
        source: source,
        description: description,
      ),
    );

    testWidgets('the tile opens the tags as the categories open: more than one '
        'can be on, and the booked movement carries them', (tester) async {
      await pumpTagged(tester);

      expect(tile('None'), findsOneWidget);
      expect(find.byType(TagPanel), findsNothing);

      await tap(tester, find.byKey(ReviewKeys.tags));
      expect(find.byKey(ReviewKeys.category), findsNothing);
      expect([for (final n in mine) on(tester, n)], [false, false, false]);

      await tap(tester, cell('Gift'));
      await tap(tester, cell('Work'));
      await tap(tester, cell('Holiday'));
      await tap(tester, cell('Holiday'));
      expect([for (final n in mine) on(tester, n)], [true, false, true]);

      await tap(tester, find.byKey(TagPanel.doneKey));
      expect(find.byType(TagPanel), findsNothing);
      // In the order of the owner's list, not of the touches.
      expect(tile('Work, Gift'), findsOneWidget);

      await tap(tester, find.byKey(ReviewKeys.approve));
      expect((await booked(tester)).single.tags, ['Work', 'Gift']);
    });

    testWidgets('with no tag of their own there is no tile', (tester) async {
      await pumpTagged(tester, tags: const []);

      expect(find.byKey(ReviewKeys.tags), findsNothing);
    });

    testWidgets('on an income, which has no split, the tags stand beside the '
        'date', (tester) async {
      await pumpTagged(tester, amount: 10, type: 'income');

      expect(
        tester.getTopLeft(find.byKey(ReviewKeys.tags)).dy,
        tester.getTopLeft(find.byKey(ReviewKeys.date)).dy,
      );
    });

    testWidgets('a transfer still to be decided takes them too', (
      tester,
    ) async {
      await pumpTagged(
        tester,
        amount: -500,
        type: 'undecided',
        source: 'widiba',
      );

      await choose(tester, ['Work']);
      await tap(tester, find.byKey(ReviewKeys.kindTransfer));
      await tap(tester, find.byKey(ReviewKeys.destination('rev')));
      await tap(tester, find.byKey(ReviewKeys.approve));

      final tx = (await booked(tester)).single;
      expect((tx.type, tx.tags.join()), ('transfer', 'Work'));
    });

    testWidgets('a draft in another currency takes them too, and the keypad '
        'comes back', (tester) async {
      await pumpTagged(
        tester,
        description: 'Steam · 12,50 USD',
        amount: -12.5,
        estimate: 11.43,
      );

      await tap(tester, find.byKey(ReviewKeys.tags));
      expect(find.byType(Keypad), findsNothing);
      await tap(tester, cell('Holiday'));
      await tap(tester, find.byKey(TagPanel.doneKey));
      await tap(
        tester,
        find.descendant(
          of: find.byType(Keypad),
          matching: find.text('Approve'),
        ),
      );

      final tx = (await booked(tester)).single;
      expect((tx.amount, tx.tags.join()), (-11.43, 'Holiday'));
    });
  });
}
