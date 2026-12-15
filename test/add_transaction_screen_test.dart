import 'dart:async';
import 'dart:math' as math;
import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart'
    show AppDatabase, CategoriesCompanion, TransactionsCompanion;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/services/ocr_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/add_rules.dart' show splitAngle;
import 'package:budgetti/core/widgets/instrument/dials.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/features/transactions/add_transaction_screen.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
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

/// The camera's answer, whatever the lens saw.
class _Ocr implements OcrService {
  _Ocr(this.result);
  final ReceiptOcrResult result;

  @override
  Future<ReceiptOcrResult> recognizeReceipt(String imagePath) async => result;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// What the screen asks the ledger to write. Everything else is not its business.
class _Spy implements FinanceService {
  final saved = <Transaction>[];
  Object? failure;
  Completer<void>? hold;

  @override
  Future<void> addTransaction(Transaction t, {bool followUp = true}) async {
    await hold?.future;
    if (failure != null) throw failure!;
    saved.add(t);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Aggiungi as its board draws it (Aggiungi3.png, Comandi.png): the display, the
/// keypad, the kind switch and the five fields, with the panels that stand in the
/// keypad's place. Made-up data only; today is Monday 14 December 2026.
void main() {
  setUpAll(() async {
    _ensureSqlite();
    await loadGeist();
  });

  final monday = DateTime(2026, 12, 14, 9);

  Category category(String name, String type) => Category(
    id: 'cat_$name',
    userId: 'u',
    name: name,
    iconCode: 0,
    colorHex: 0x123456,
    type: type,
  );

  Account account(
    String id,
    String name,
    double balance, {
    bool isDefault = false,
  }) => Account(
    id: id,
    name: name,
    balance: balance,
    currency: 'EUR',
    providerName: '',
    isDefault: isDefault,
  );

  Transaction past(
    double amount, {
    String description = 'Esselunga',
    double share = 0,
  }) => Transaction(
    id: '$description$amount',
    accountId: 'w1',
    amount: amount,
    date: DateTime(2026, 12, 1),
    description: description,
    category: 'Spesa alimentare',
    type: 'expense',
    othersShare: share,
  );

  late _Spy spy;

  /// The screen over a base route, so closing and the page that follows a save
  /// are seen. [seed] fills the database the category suggestion reads.
  Future<void> pump(
    WidgetTester tester, {
    String language = 'it',
    Transaction? prefill,
    Future<void> Function(Transaction)? onSave,
    List<Transaction> history = const [],
    Future<void> Function(AppDatabase db)? seed,
    OcrService? ocr,
    List<Transaction> shared = const [],
    Stream<List<Transaction>>? sharedFeed,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    if (seed != null) await tester.runAsync(() => seed(db));
    spy = _Spy();
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          financeServiceProvider.overrideWithValue(spy),
          if (ocr != null) ocrServiceProvider.overrideWithValue(ocr),
          shareTransactionsProvider.overrideWith(
            (ref) => sharedFeed ?? Stream.value(shared),
          ),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(
              name: 'EUR',
              locale: language == 'it' ? 'it_IT' : 'en_US',
            ),
          ),
          transactionsProvider(
            null,
          ).overrideWith((ref) => Stream.value(history)),
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              account('w1', 'Revolut', 1200.50, isDefault: true),
              account('w2', 'Widiba', 8000),
              account('w3', 'PayPal', 220),
            ]),
          ),
          categoriesProvider.overrideWith(
            (ref) => Stream.value([
              category('Spesa alimentare', 'expense'),
              category('Ristoranti', 'expense'),
              category('Auto', 'expense'),
              category('Lavoro', 'income'),
              category('Rimborsi', 'income'),
            ]),
          ),
          tagsProvider.overrideWith((ref) => Stream.value(<Tag>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => AddTransactionScreen(
                        now: monday,
                        prefill: prefill,
                        onSave: onSave,
                      ),
                    ),
                  ),
                  child: const Text('apri'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String keys) async {
    for (final k in keys.split('')) {
      await tester.tap(find.byKey(Keypad.keyOf(k == ',' ? '.' : k)));
      await tester.pump();
    }
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Keypad.keyOf(key)));
    await tester.pumpAndSettle();
  }

  Future<void> describe(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(AddTransactionScreen.descriptionKey),
        matching: find.byType(TextField),
      ),
      text,
    );
    await tester.pump(const Duration(milliseconds: 600)); // the debounce
    await tester.pumpAndSettle();
  }

  Future<void> tapTile(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  bool keypadShown() => find.byKey(Keypad.keyOf('7')).evaluate().isNotEmpty;

  group('the keypad', () {
    testWidgets(
      'types the amount with the decimal comma, and back takes a key off',
      (tester) async {
        await pump(tester);

        await press(tester, '54,20');
        expect(find.text('54,20'), findsOneWidget);

        await tapKey(tester, 'back');
        expect(find.text('54,2'), findsOneWidget);
      },
    );

    testWidgets('writes the dot in English', (tester) async {
      await pump(tester, language: 'en');
      expect(find.text('––.––'), findsOneWidget);

      await press(tester, '54,2');

      expect(find.text('54.2'), findsOneWidget);
    });

    testWidgets('shows the sign of an income and none on an expense', (
      tester,
    ) async {
      await pump(tester);
      await press(tester, '43,00');
      expect(find.text('43,00'), findsOneWidget);

      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();
      expect(find.text('+43,00'), findsOneWidget);

      await tester.tap(find.text('Giroconto'));
      await tester.pumpAndSettle();
      expect(find.text('43,00'), findsOneWidget);
    });

    testWidgets('an empty display is dashes, never a zero', (tester) async {
      await pump(tester);

      expect(find.text('––,––'), findsOneWidget);
    });

    testWidgets('says the day on the display: Lunedì 14 dicembre', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Lunedì 14 dicembre'), findsOneWidget);
    });
  });

  group('a field puts its panel in place of the keypad', () {
    testWidgets(
      'Categoria shows the grid, and touching it again puts the keypad back',
      (tester) async {
        await pump(tester);
        expect(keypadShown(), isTrue);

        await tapTile(tester, AddTransactionScreen.categoryKey);
        expect(keypadShown(), isFalse);
        expect(find.byKey(CategoryPanel.cellKey('Ristoranti')), findsOneWidget);

        await tapTile(tester, AddTransactionScreen.categoryKey);
        expect(keypadShown(), isTrue);
        expect(find.byKey(CategoryPanel.cellKey('Ristoranti')), findsNothing);
      },
    );

    testWidgets('choosing a category closes the panel and the tile says it', (
      tester,
    ) async {
      await pump(tester);
      await press(tester, '12');

      await tapTile(tester, AddTransactionScreen.categoryKey);
      await tester.tap(find.byKey(CategoryPanel.cellKey('Ristoranti')));
      await tester.pumpAndSettle();

      expect(keypadShown(), isTrue);
      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.categoryKey),
          matching: find.text('Ristoranti'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('12'),
        findsOneWidget,
        reason: 'the amount is where it was',
      );
    });

    testWidgets('the grid holds the categories of the kind being typed', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();

      await tapTile(tester, AddTransactionScreen.categoryKey);

      expect(find.byKey(CategoryPanel.cellKey('Lavoro')), findsOneWidget);
      expect(find.byKey(CategoryPanel.cellKey('Ristoranti')), findsNothing);
    });

    testWidgets(
      'Conto lists the accounts with what each holds, and choosing one closes it',
      (tester) async {
        await pump(tester);

        await tapTile(tester, AddTransactionScreen.accountKey);
        expect(keypadShown(), isFalse);
        expect(find.text('Widiba'), findsOneWidget);
        expect(find.textContaining('8.000,00'), findsOneWidget);

        await tester.tap(find.byKey(AccountPanel.rowKey('w2')));
        await tester.pumpAndSettle();

        expect(keypadShown(), isTrue);
        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.accountKey),
            matching: find.text('Widiba'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('touching another field swaps the panels, never stacks them', (
      tester,
    ) async {
      await pump(tester);

      await tapTile(tester, AddTransactionScreen.categoryKey);
      await tapTile(tester, AddTransactionScreen.accountKey);

      expect(find.byKey(CategoryPanel.cellKey('Ristoranti')), findsNothing);
      expect(find.byKey(AccountPanel.rowKey('w1')), findsOneWidget);
    });

    testWidgets('the keyboard of the description stands where the keypad is', (
      tester,
    ) async {
      await pump(tester);
      expect(keypadShown(), isTrue);

      await tester.tap(find.byKey(AddTransactionScreen.descriptionKey));
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expect(keypadShown(), isFalse);

      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(keypadShown(), isTrue, reason: 'Back closed the keyboard');
    });

    testWidgets('typing a description gives an open panel up', (tester) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.categoryKey);
      expect(find.byType(CategoryPanel), findsOneWidget);

      await tester.tap(find.byKey(AddTransactionScreen.descriptionKey));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryPanel), findsNothing);
      expect(keypadShown(), isTrue);
    });
  });

  group('the day', () {
    testWidgets('the tile says Oggi', (tester) async {
      await pump(tester);

      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.dateKey),
          matching: find.text('Oggi'),
        ),
        findsOneWidget,
      );
    });
  });

  group('the date wheel', () {
    /// A finger turning clockwise through [steps] of [each] degrees, a hundred
    /// milliseconds apart (slow: a day a notch). A notch is 6 degrees; a hair
    /// more, so the float error of an angle read back from a position never
    /// leaves a notch unturned.
    Future<void> turn(
      WidgetTester tester, {
      required int steps,
      required double each,
    }) async {
      final box = find.byType(JogWheel);
      final size = tester.getSize(box);
      final centre = tester.getTopLeft(box) + JogWheel.centreOf(size);
      Offset rim(double degrees) {
        final a = degrees * math.pi / 180;
        return centre + Offset(60 * math.sin(a), -60 * math.cos(a));
      }

      final gesture = await tester.startGesture(rim(0));
      var t = Duration.zero;
      for (var i = 1; i <= steps; i++) {
        t += const Duration(milliseconds: 100);
        await gesture.moveTo(rim(i * each), timeStamp: t);
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    Finder dateTileText(String text) => find.descendant(
      of: find.byKey(AddTransactionScreen.dateKey),
      matching: find.text(text),
    );

    testWidgets('the date tile opens the wheel where the keypad was', (
      tester,
    ) async {
      await pump(tester);

      await tapTile(tester, AddTransactionScreen.dateKey);

      expect(find.byType(JogWheel), findsOneWidget);
      expect(keypadShown(), isFalse);
      // Nothing has moved yet, so the display does not say "moved".
      expect(find.textContaining('Spostata'), findsNothing);
    });

    testWidgets('turning it back moves the day on the tile and the display', (
      tester,
    ) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.dateKey);

      await turn(tester, steps: 3, each: 6.1);

      expect(dateTileText('11 dic'), findsOneWidget);
      expect(find.textContaining('Venerdì 11 dicembre'), findsOneWidget);
      // The face names the weekday, the day itself under it.
      expect(find.text('Venerdì'), findsOneWidget);
      expect(find.text('11 dicembre'), findsOneWidget);
      expect(
        find.text(
          'Spostata a venerdì 11 dicembre. Scorrendo più veloce salta di una settimana.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Oggi snaps back to today', (tester) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.dateKey);
      await turn(tester, steps: 3, each: 6.1);

      await tester.tap(find.byKey(DatePanel.todayKey));
      await tester.pumpAndSettle();

      expect(dateTileText('Oggi'), findsOneWidget);
    });

    testWidgets('Fatto gives the keypad its place back, the day kept', (
      tester,
    ) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.dateKey);
      await turn(tester, steps: 2, each: 6.1);

      await tester.tap(find.byKey(DatePanel.doneKey));
      await tester.pumpAndSettle();

      expect(keypadShown(), isTrue);
      expect(dateTileText('12 dic'), findsOneWidget);
    });

    testWidgets('the day chosen is the day saved, with the time of day', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Esselunga');
      await press(tester, '54,20');
      await tapTile(tester, AddTransactionScreen.dateKey);
      await turn(tester, steps: 3, each: 6.1);
      await tester.tap(find.byKey(DatePanel.doneKey));
      await tester.pumpAndSettle();

      await tapKey(tester, 'save');

      expect(spy.saved.single.date, DateTime(2026, 12, 11, 9));
    });

    testWidgets('the wheel never carries the day past today', (tester) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.dateKey);

      await turn(tester, steps: 5, each: -6.1); // anticlockwise: forward

      expect(dateTileText('Oggi'), findsOneWidget);
    });
  });

  group('the split', () {
    Offset knobAt(WidgetTester tester, int people) {
      final knob = find.byType(NotchKnob);
      final size = tester.getSize(knob);
      final centre = tester.getTopLeft(knob) + NotchKnob.centreOf(size);
      final a = splitAngle(people) * math.pi / 180;
      final r = size.shortestSide * 0.4;
      return centre + Offset(r * math.sin(a), -r * math.cos(a));
    }

    Future<void> openKnob(WidgetTester tester, {String amount = '129'}) async {
      await press(tester, amount);
      await tapTile(tester, AddTransactionScreen.splitKey);
    }

    Future<void> setPeople(WidgetTester tester, int people) async {
      await tester.tapAt(knobAt(tester, people));
      await tester.pumpAndSettle();
    }

    Finder splitTileText(String text) => find.descendant(
      of: find.byKey(AddTransactionScreen.splitKey),
      matching: find.text(text),
    );

    testWidgets(
      'the tile opens the knob where the keypad was, not shared yet',
      (tester) async {
        await pump(tester);

        expect(splitTileText('No'), findsOneWidget);
        await tapTile(tester, AddTransactionScreen.splitKey);

        expect(find.byType(NotchKnob), findsOneWidget);
        expect(keypadShown(), isFalse);
      },
    );

    testWidgets('a dinner for three says what the others owe, in words', (
      tester,
    ) async {
      await pump(tester);
      await openKnob(tester);

      await setPeople(tester, 3);

      expect(splitTileText('In 3'), findsOneWidget);
      expect(
        find.text(
          'Gli altri ti devono 86,00 €. Nei tuoi conti entra solo la tua parte, 43,00 €.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('it saves the share the editor writes: 86 owed of 129', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Cena da Gino');
      await openKnob(tester);
      await setPeople(tester, 3);
      await tester.tap(find.byKey(SplitPanel.doneKey));
      await tester.pumpAndSettle();

      await tapKey(tester, 'save');

      final t = spy.saved.single;
      expect(t.amount, -129);
      expect(t.othersShare, 86);
      expect(
        ownShare(t),
        -43,
        reason: 'the owner\'s part, as every analytic reads it',
      );
    });

    testWidgets('the amount may come after the knob', (tester) async {
      await pump(tester);
      await describe(tester, 'Cena');
      await tapTile(tester, AddTransactionScreen.splitKey);
      await setPeople(tester, 3);
      await tester.tap(find.byKey(SplitPanel.doneKey));
      await tester.pumpAndSettle();
      await press(tester, '60');

      await tapKey(tester, 'save');

      expect(spy.saved.single.othersShare, 40);
    });

    testWidgets('of which I offer keeps that part in the owner\'s share', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Cena');
      await openKnob(tester);
      await setPeople(tester, 3);

      await tester.tap(find.byKey(SplitPanel.moreKey));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Gli altri ti devono 43,00 €. Nei tuoi conti entra solo la tua parte, 86,00 €.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(SplitPanel.doneKey));
      await tester.pumpAndSettle();
      await tapKey(tester, 'save');

      expect(spy.saved.single.othersShare, 43);
    });

    testWidgets(
      'the offer stops at the whole table, and turning the knob down follows',
      (tester) async {
        await pump(tester);
        await openKnob(tester);
        await setPeople(tester, 3);
        await tester.tap(find.byKey(SplitPanel.moreKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(SplitPanel.moreKey));
        await tester.pumpAndSettle();

        // Two offered of three: at the end (+ is off), and nobody owes anything.
        final more = tester.widget<Semantics>(
          find
              .descendant(
                of: find.byKey(SplitPanel.moreKey),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(more.properties.enabled, isFalse);

        await setPeople(tester, 2); // two people: one offered at most
        expect(
          find.descendant(
            of: find.byKey(SplitPanel.offeredKey),
            matching: find.text('1'),
          ),
          findsOneWidget,
          reason: 'two offered of two does not exist: the offer follows down',
        );
        await tester.tap(find.byKey(SplitPanel.doneKey));
        await tester.pumpAndSettle();
        await describe(tester, 'Cena');
        await tapKey(tester, 'save');
        expect(
          spy.saved.single.othersShare,
          0,
          reason: 'one of two offered: nobody owes',
        );
      },
    );

    testWidgets('touching the kind already chosen keeps the split', (
      tester,
    ) async {
      await pump(tester);
      await openKnob(tester);
      await setPeople(tester, 3);

      await tester.tap(find.text('Spesa'));
      await tester.pumpAndSettle();

      expect(splitTileText('In 3'), findsOneWidget);
    });

    testWidgets('Ho anticipato tutto: the others owe the whole amount', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Biglietti');
      await openKnob(tester, amount: '80');

      await tester.tap(find.byKey(SplitPanel.allKey));
      await tester.pumpAndSettle();

      expect(splitTileText('Tutto'), findsOneWidget);
      expect(
        find.text(
          'Gli altri ti devono 80,00 €. Nei tuoi conti entra solo la tua parte, 0,00 €.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(SplitPanel.doneKey));
      await tester.pumpAndSettle();
      await tapKey(tester, 'save');
      expect(spy.saved.single.othersShare, 80);
    });

    testWidgets('pressing it again, or turning the knob, takes it back', (
      tester,
    ) async {
      await pump(tester);
      await openKnob(tester, amount: '80');
      await tester.tap(find.byKey(SplitPanel.allKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SplitPanel.allKey));
      await tester.pumpAndSettle();
      expect(splitTileText('No'), findsOneWidget);

      await tester.tap(find.byKey(SplitPanel.allKey));
      await tester.pumpAndSettle();
      await setPeople(tester, 4);
      expect(splitTileText('In 4'), findsOneWidget);
    });

    testWidgets('a share is dropped when the kind changes', (tester) async {
      await pump(tester);
      await openKnob(tester);
      await setPeople(tester, 3);

      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spesa'));
      await tester.pumpAndSettle();

      expect(splitTileText('No'), findsOneWidget);
    });

    testWidgets('a share counts as typed: closing asks to discard', (
      tester,
    ) async {
      await pump(tester);
      await tapTile(tester, AddTransactionScreen.splitKey);
      await setPeople(tester, 3);

      await tester.tap(find.bySemanticsLabel('Chiudi'));
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
    });
  });

  group('Restituisce', () {
    final dinner = Transaction(
      id: 'dinner',
      accountId: 'w1',
      amount: -129,
      date: DateTime(2026, 12, 13),
      description: 'Cena da Gino',
      category: 'Ristoranti',
      type: 'expense',
      othersShare: 86,
    );
    final settled = Transaction(
      id: 'old',
      accountId: 'w1',
      amount: -60,
      date: DateTime(2026, 11, 2),
      description: 'Pizza',
      category: 'Ristoranti',
      type: 'expense',
      othersShare: 20,
    );

    Future<void> asIncome(
      WidgetTester tester, {
      List<Transaction>? shared,
    }) async {
      await pump(tester, shared: shared ?? [dinner, settled]);
      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();
    }

    Finder reimbursesText(String text) => find.descendant(
      of: find.byKey(AddTransactionScreen.reimbursesKey),
      matching: find.text(text),
    );

    testWidgets('an income offers Restituisce, to start with none', (
      tester,
    ) async {
      await asIncome(tester);

      expect(reimbursesText('No'), findsOneWidget);
      expect(find.byKey(AddTransactionScreen.categoryKey), findsOneWidget);
    });

    testWidgets('an expense offers no such thing', (tester) async {
      await pump(tester, shared: [dinner]);

      expect(find.byKey(AddTransactionScreen.reimbursesKey), findsNothing);
    });

    testWidgets(
      'the panel lists the shared expenses, newest first, with what is owed',
      (tester) async {
        await asIncome(tester);

        await tapTile(tester, AddTransactionScreen.reimbursesKey);

        expect(find.byKey(ReimbursePanel.noneKey), findsOneWidget);
        final first = tester.getTopLeft(
          find.byKey(ReimbursePanel.rowKey('dinner')),
        );
        final second = tester.getTopLeft(
          find.byKey(ReimbursePanel.rowKey('old')),
        );
        expect(first.dy, lessThan(second.dy));
        expect(
          find.descendant(
            of: find.byKey(ReimbursePanel.rowKey('dinner')),
            matching: find.textContaining('13 dic'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'linking one fills a blank amount with what is owed and says it is not income',
      (tester) async {
        await asIncome(tester);
        await tapTile(tester, AddTransactionScreen.reimbursesKey);

        await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
        await tester.pumpAndSettle();

        expect(reimbursesText('Cena da Gino, 13 dic'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.displayKey),
            matching: find.text('+86,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Non conta come entrata: chiude quello che ti dovevano per Cena da Gino.',
          ),
          findsOneWidget,
        );
        expect(keypadShown(), isTrue);
      },
    );

    testWidgets('an amount already typed is left alone', (tester) async {
      await asIncome(tester);
      await press(tester, '50');
      await tapTile(tester, AddTransactionScreen.reimbursesKey);

      await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.displayKey),
          matching: find.text('+50'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'the account takes the place of the category, as on the board',
      (tester) async {
        await asIncome(tester);
        await tapTile(tester, AddTransactionScreen.reimbursesKey);

        await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
        await tester.pumpAndSettle();

        expect(find.byKey(AddTransactionScreen.categoryKey), findsNothing);
        expect(find.byKey(AddTransactionScreen.accountKey), findsOneWidget);
      },
    );

    testWidgets('it is saved with the link, and counts for nothing as income', (
      tester,
    ) async {
      await asIncome(tester);
      await describe(tester, 'Bonifico da Luca');
      await tapTile(tester, AddTransactionScreen.reimbursesKey);
      await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
      await tester.pumpAndSettle();

      await tapKey(tester, 'save');

      final t = spy.saved.single;
      expect(t.type, 'income');
      expect(t.amount, 86);
      expect(t.reimbursesId, 'dinner');
      expect(ownShare(t), 0, reason: 'a reimbursement is never income');
      expect(t.othersShare, 0);
    });

    testWidgets(
      'Non è un rimborso takes the link back, and the category returns',
      (tester) async {
        await asIncome(tester);
        await tapTile(tester, AddTransactionScreen.reimbursesKey);
        await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
        await tester.pumpAndSettle();

        await tapTile(tester, AddTransactionScreen.reimbursesKey);
        await tester.tap(find.byKey(ReimbursePanel.noneKey));
        await tester.pumpAndSettle();

        expect(reimbursesText('No'), findsOneWidget);
        expect(find.byKey(AddTransactionScreen.categoryKey), findsOneWidget);
      },
    );

    testWidgets('touching the kind already chosen keeps the link', (
      tester,
    ) async {
      await asIncome(tester);
      await tapTile(tester, AddTransactionScreen.reimbursesKey);
      await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();

      expect(reimbursesText('No'), findsNothing);
    });

    testWidgets('a link whose expense is gone still says it is no income', (
      tester,
    ) async {
      final feed = StreamController<List<Transaction>>();
      addTearDown(feed.close);
      feed.add([dinner]);
      await pump(tester, sharedFeed: feed.stream);
      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();
      await tapTile(tester, AddTransactionScreen.reimbursesKey);
      await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
      await tester.pumpAndSettle();

      feed.add([]); // the expense is deleted, or unshared, meanwhile
      await tester.pumpAndSettle();

      expect(
        find.text('Non conta come entrata: la spesa che chiude non c\'è più.'),
        findsOneWidget,
      );
    });

    testWidgets('a link is dropped when the kind changes', (tester) async {
      await asIncome(tester);
      await tapTile(tester, AddTransactionScreen.reimbursesKey);
      await tester.tap(find.byKey(ReimbursePanel.rowKey('dinner')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Spesa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();

      expect(reimbursesText('No'), findsOneWidget);
    });
  });

  group('saving', () {
    testWidgets(
      'an expense is saved negative, in the account and category shown',
      (tester) async {
        await pump(tester);
        await describe(tester, 'Esselunga');
        await press(tester, '54,20');

        await tapKey(tester, 'save');

        final t = spy.saved.single;
        expect(t.amount, -54.20);
        expect(t.type, 'expense');
        expect(t.description, 'Esselunga');
        expect(t.category, 'Spesa alimentare');
        expect(t.accountId, 'w1');
        expect(t.toAccountId, isNull);
        expect(t.date, monday);
      },
    );

    testWidgets('an income is saved positive, in a category of its kind', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Entrata'));
      await tester.pumpAndSettle();
      await describe(tester, 'Fattura');
      await press(tester, '1830');

      await tapKey(tester, 'save');

      final t = spy.saved.single;
      expect(t.amount, 1830);
      expect(t.type, 'income');
      expect(t.category, 'Lavoro');
    });

    testWidgets('a Giroconto is one transaction between two of the accounts', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Giroconto'));
      await tester.pumpAndSettle();
      await describe(tester, 'Ricarica');
      await press(tester, '50');
      await tapTile(tester, AddTransactionScreen.toAccountKey);
      await tester.tap(find.byKey(AccountPanel.rowKey('w3')));
      await tester.pumpAndSettle();

      await tapKey(tester, 'save');

      final t = spy.saved.single;
      expect(t.type, 'transfer');
      expect(t.accountId, 'w1');
      expect(t.toAccountId, 'w3');
      expect(t.amount, 50);
      expect(t.category, 'Transfer');
    });

    testWidgets(
      'a Giroconto into its own account is refused where it is chosen',
      (tester) async {
        await pump(tester);
        await tester.tap(find.text('Giroconto'));
        await tester.pumpAndSettle();
        await describe(tester, 'Ricarica');
        await press(tester, '50');
        await tapTile(tester, AddTransactionScreen.toAccountKey);
        await tester.tap(find.byKey(AccountPanel.rowKey('w1')));
        await tester.pumpAndSettle();

        await tapKey(tester, 'save');

        expect(spy.saved, isEmpty);
        expect(
          find.text('Seleziona un conto di destinazione diverso'),
          findsOneWidget,
        );
      },
    );

    testWidgets('no amount is refused on the display and writes nothing', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Esselunga');

      await tapKey(tester, 'save');

      expect(spy.saved, isEmpty);
      expect(find.text("Inserisci l'importo"), findsOneWidget);
    });

    testWidgets('no description is refused on its tile and writes nothing', (
      tester,
    ) async {
      await pump(tester);
      await press(tester, '5');

      await tapKey(tester, 'save');

      expect(spy.saved, isEmpty);
      final hint = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(AddTransactionScreen.descriptionKey),
          matching: find.byType(TextField),
        ),
      );
      expect(hint.decoration?.hintText, 'Inserisci una descrizione');
    });

    testWidgets('a refusal goes away on the next key', (tester) async {
      await pump(tester);
      await tapKey(tester, 'save');
      expect(find.text("Inserisci l'importo"), findsOneWidget);

      await press(tester, '5');

      expect(find.text("Inserisci l'importo"), findsNothing);
    });

    testWidgets('a failing save says so and stays open, ready to retry', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Esselunga');
      await press(tester, '5');
      spy.failure = StateError('disk full');

      await tapKey(tester, 'save');

      expect(find.byType(AddTransactionScreen), findsOneWidget);
      expect(
        find.text('Errore: Qualcosa è andato storto. Riprova.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.displayKey),
          matching: find.text('5'),
        ),
        findsOneWidget,
        reason: 'what was typed is kept',
      );

      spy.failure = null;
      await tapKey(tester, 'save');
      expect(spy.saved, hasLength(1));
    });

    testWidgets('a double tap is one transaction', (tester) async {
      await pump(tester);
      await describe(tester, 'Esselunga');
      await press(tester, '5');
      spy.hold = Completer<void>();

      await tester.tap(find.byKey(Keypad.keyOf('save')));
      await tester.pump();
      await tester.tap(find.byKey(Keypad.keyOf('save')), warnIfMissed: false);
      await tester.pump();
      spy.hold!.complete();
      await tester.pumpAndSettle();

      expect(spy.saved, hasLength(1));
    });

    testWidgets(
      'the new transaction opens on its own page, and back leaves Aggiungi behind',
      (tester) async {
        await pump(tester);
        await describe(tester, 'Esselunga');
        await press(tester, '54,20');

        await tapKey(tester, 'save');

        expect(find.byType(TransactionDetailScreen), findsOneWidget);
        expect(find.byType(AddTransactionScreen), findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('apri'), findsOneWidget);
      },
    );
  });

  group('a draft from the inbox', () {
    final draft = Transaction(
      id: 'draft',
      accountId: '',
      amount: -12.5,
      date: DateTime(2026, 12, 12),
      description: 'Vega Carburanti',
      category: 'Gone',
      type: 'expense',
    );

    testWidgets(
      'starts with its amount and description, a dead category defaulted and the default account',
      (tester) async {
        await pump(tester, prefill: draft, onSave: (_) async {});

        expect(find.text('12,50'), findsOneWidget);
        expect(find.text('Vega Carburanti'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.categoryKey),
            matching: find.text('Spesa alimentare'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.accountKey),
            matching: find.text('Revolut'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('is handed to onSave, closes, and opens no page', (
      tester,
    ) async {
      Transaction? approved;
      await pump(tester, prefill: draft, onSave: (t) async => approved = t);

      await tapKey(tester, 'save');

      expect(approved!.amount, -12.5);
      expect(spy.saved, isEmpty);
      expect(find.byType(AddTransactionScreen), findsNothing);
      expect(find.byType(TransactionDetailScreen), findsNothing);
    });
  });

  group('closing with what was typed', () {
    testWidgets('an untouched screen closes at once', (tester) async {
      await pump(tester);

      await tester.tap(find.bySemanticsLabel('Chiudi'));
      await tester.pumpAndSettle();

      expect(find.byType(AddTransactionScreen), findsNothing);
    });

    testWidgets(
      'a typed amount asks before it is thrown away, and Continua keeps it',
      (tester) async {
        await pump(tester);
        await press(tester, '54');

        await tester.tap(find.bySemanticsLabel('Chiudi'));
        await tester.pumpAndSettle();
        expect(find.text('Scartare le modifiche?'), findsOneWidget);

        await tester.tap(find.text('Continua a modificare'));
        await tester.pumpAndSettle();
        expect(find.byType(AddTransactionScreen), findsOneWidget);
        expect(find.text('54'), findsOneWidget);
      },
    );

    testWidgets('Scarta closes it and writes nothing', (tester) async {
      await pump(tester);
      await press(tester, '54');

      await tester.tap(find.bySemanticsLabel('Chiudi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scarta'));
      await tester.pumpAndSettle();

      expect(find.byType(AddTransactionScreen), findsNothing);
      expect(spy.saved, isEmpty);
    });

    testWidgets('a typed description asks too, and the system Back too', (
      tester,
    ) async {
      await pump(tester);
      await describe(tester, 'Esselunga');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
    });
  });

  group('the receipt scan', () {
    /// The camera app hands back one picture (the platform channel is the
    /// seam image_picker leaves to a test).
    void camera(WidgetTester tester, {String? path = '/receipt.jpg'}) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/image_picker'),
        (call) async => path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          null,
        ),
      );
    }

    testWidgets('a receipt fills the amount, the description and the day', (
      tester,
    ) async {
      camera(tester);
      await pump(
        tester,
        ocr: _Ocr(
          ReceiptOcrResult(
            merchant: 'Conad',
            amount: 23.4,
            date: DateTime(2026, 12, 11),
          ),
        ),
      );

      await tapKey(tester, 'scan');

      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.displayKey),
          matching: find.text('23,40'),
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextField, 'Conad'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.dateKey),
          matching: find.text('11 dic'),
        ),
        findsOneWidget,
      );
      expect(find.text('Ricevuta scansionata'), findsOneWidget);
    });

    testWidgets('a receipt it cannot read leaves what was typed alone', (
      tester,
    ) async {
      camera(tester);
      await pump(tester, ocr: _Ocr(ReceiptOcrResult()));
      await press(tester, '15');

      await tapKey(tester, 'scan');

      expect(
        find.descendant(
          of: find.byKey(AddTransactionScreen.displayKey),
          matching: find.text('15'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('closing the camera changes nothing', (tester) async {
      camera(tester, path: null);
      await pump(
        tester,
        ocr: _Ocr(ReceiptOcrResult(merchant: 'Conad', amount: 23.4)),
      );

      await tapKey(tester, 'scan');

      expect(find.text('Ricevuta scansionata'), findsNothing);
      expect(find.widgetWithText(TextField, 'Conad'), findsNothing);
    });
  });

  group('what the ledger knows', () {
    testWidgets('a merchant seen before says what it usually costs', (
      tester,
    ) async {
      await pump(tester, history: [past(-54.20), past(-52)]);

      await describe(tester, 'Esselunga');

      expect(
        find.text('Da Esselunga spendi in media 53\u00A0€ a volta.'),
        findsOneWidget,
      );
    });

    testWidgets('a merchant seen once says nothing', (tester) async {
      await pump(tester, history: [past(-54.20)]);

      await describe(tester, 'Esselunga');

      expect(find.textContaining('spendi in media'), findsNothing);
    });

    group('the description files the category as last time', () {
      Future<void> seedConad(AppDatabase db) async {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: 'c_ristoranti',
                name: 'Ristoranti',
                iconCode: 0,
                colorHex: 0,
                type: 'expense',
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: 'old',
                amount: -20,
                description: 'CONAD ADRIATICO',
                category: 'Ristoranti',
                type: const Value('expense'),
                date: DateTime(2026, 1, 5),
              ),
            );
      }

      testWidgets('a merchant the ledger knows fills the category', (
        tester,
      ) async {
        await pump(tester, seed: seedConad);

        await describe(tester, 'Conad');

        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.categoryKey),
            matching: find.text('Ristoranti'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a category the owner picked is not overridden', (
        tester,
      ) async {
        await pump(tester, seed: seedConad);
        await tapTile(tester, AddTransactionScreen.categoryKey);
        await tester.tap(find.byKey(CategoryPanel.cellKey('Auto')));
        await tester.pumpAndSettle();

        await describe(tester, 'Conad');

        expect(
          find.descendant(
            of: find.byKey(AddTransactionScreen.categoryKey),
            matching: find.text('Auto'),
          ),
          findsOneWidget,
        );
      });
    });
  });
}
