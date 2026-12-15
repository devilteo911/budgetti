import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/settings/wallet_editor_screen.dart';
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/manage_pump.dart';

final _today = DateTime(2026, 6, 10);

Account _revolut({double initial = 500, DateTime? since, bool def = false}) =>
    Account(
      id: 'r',
      name: 'Revolut',
      balance: initial,
      initialBalance: initial,
      currency: 'EUR',
      providerName: 'Local',
      isDefault: def,
      initialBalanceDate: since,
    );

/// *Modifica conto* (KitImpostazioni.png): the initial amount on the keypad's
/// display, the name and the start date as tiles, the default as a switch, and
/// *Elimina* in the keypad's extra slot, only for an account that exists.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  final save = find.byKey(Keypad.keyOf('save'));
  final scan = find.byKey(Keypad.keyOf('scan'));

  Future<void> press(WidgetTester tester, String keys) async {
    for (final k in keys.split('')) {
      await tester.tap(find.byKey(Keypad.keyOf(k)));
      await tester.pump();
    }
  }

  String? figure(WidgetTester tester) =>
      tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).figure;

  Future<({FinanceService finance})> open(
    WidgetTester tester, {
    Account? wallet,
    List<Account> others = const [],
    Locale locale = const Locale('en'),
    bool failing = false,
  }) async {
    final h = await pumpManage(
      tester,
      locale: locale,
      failing: failing,
      screen: WalletEditorScreen(wallet: wallet, now: _today),
      seed: (f) async {
        for (final a in [?wallet, ...others]) {
          await f.addAccount(a);
        }
      },
    );
    return (finance: h.finance);
  }

  manageTest('a new account: the display waits for an amount, no delete key', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('New account'), findsOneWidget);
    expect(find.text('Initial amount'), findsOneWidget);
    expect(figure(tester), isNull);
    expect(find.text('Jun 10, 2026'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(scan, findsNothing);
  });

  manageTest('the keypad types the amount on the display', (tester) async {
    await open(tester);

    await press(tester, '1240.5');
    expect(figure(tester), '1,240.5');
    await press(tester, '0');
    expect(figure(tester), '1,240.50');
  });

  manageTest('in Italian: the comma, and the board\'s words', (tester) async {
    await open(tester, locale: const Locale('it'));

    expect(find.text('Nuovo conto'), findsOneWidget);
    expect(find.text('Importo iniziale'), findsOneWidget);
    expect(find.text('Data di inizio'), findsOneWidget);
    expect(find.text('Predefinito'), findsOneWidget);
    await press(tester, '1240.5');
    expect(figure(tester), '1.240,5');
  });

  manageTest('saving a new account writes it and closes the screen', (
    tester,
  ) async {
    final h = await open(tester);

    await tester.enterText(find.byKey(WalletEditorKeys.name), '  Cash  ');
    await tester.pump();
    await press(tester, '75.5');
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsNothing);
    final rows = await h.finance.getAccounts();
    final a = rows.singleWhere((a) => a.name == 'Cash');
    expect(a.initialBalance, 75.5);
    expect(a.isDefault, isFalse);
    expect(a.currency, 'EUR');
    expect(a.initialBalanceDate, DateTime(2026, 6, 10));
  });

  manageTest('no name: the tile says so and nothing is written', (
    tester,
  ) async {
    final h = await open(tester);

    await press(tester, '10');
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.byType(WalletEditorScreen), findsOneWidget);
    expect(
      (await h.finance.getAccounts()).where((a) => a.name.isEmpty),
      isEmpty,
    );
  });

  manageTest('no amount typed is an initial amount of zero', (tester) async {
    final h = await open(tester);

    await tester.enterText(find.byKey(WalletEditorKeys.name), 'Wallet');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final a = (await h.finance.getAccounts()).singleWhere(
      (a) => a.name == 'Wallet',
    );
    expect(a.initialBalance, 0);
  });

  manageTest('the Default tile is a switch, and saving it unmarks the other', (
    tester,
  ) async {
    final h = await open(tester, others: [_revolut(def: true)]);

    expect(
      tester.widget<InstrumentSwitch>(find.byType(InstrumentSwitch)).value,
      isFalse,
    );
    await tester.tap(find.byKey(WalletEditorKeys.isDefault));
    await tester.pump();
    expect(
      tester.widget<InstrumentSwitch>(find.byType(InstrumentSwitch)).value,
      isTrue,
    );
    expect(find.text('Yes'), findsOneWidget);

    await tester.enterText(find.byKey(WalletEditorKeys.name), 'Cash');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final rows = {for (final a in await h.finance.getAccounts()) a.name: a};
    expect(rows['Cash']!.isDefault, isTrue);
    expect(rows['Revolut']!.isDefault, isFalse);
  });

  manageTest('an existing account opens with what it holds', (tester) async {
    await open(tester, wallet: _revolut(since: DateTime(2026, 1)));

    expect(find.text('Edit account'), findsOneWidget);
    expect(figure(tester), '500.00');
    expect(
      tester
          .widget<TextField>(find.byKey(WalletEditorKeys.name))
          .controller!
          .text,
      'Revolut',
    );
    expect(find.text('Jan 1, 2026'), findsOneWidget);
  });

  manageTest('an account with no start date counts every transaction', (
    tester,
  ) async {
    await open(tester, wallet: _revolut());

    expect(find.text('All transactions'), findsOneWidget);
  });

  manageTest('editing writes the changes back to the same account', (
    tester,
  ) async {
    final h = await open(tester, wallet: _revolut(since: DateTime(2026, 1)));

    await tester.enterText(find.byKey(WalletEditorKeys.name), 'Revolut Pro');
    await tester.pump();
    await tester.tap(find.byKey(Keypad.keyOf('back')));
    await tester.pump();
    await press(tester, '9');
    await tester.tap(save);
    await tester.pumpAndSettle();

    final rows = await h.finance.getAccounts();
    expect(rows, hasLength(1));
    expect(rows.single.id, 'r');
    expect(rows.single.name, 'Revolut Pro');
    expect(rows.single.initialBalance, 500.09);
    expect(rows.single.initialBalanceDate, DateTime(2026, 1));
  });

  manageTest(
    'a negative initial amount keeps its sign through a save, shown with it',
    (tester) async {
      final h = await open(tester, wallet: _revolut(initial: -120.5));

      expect(figure(tester), '−120.50');
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect((await h.finance.getAccounts()).single.initialBalance, -120.5);
    },
  );

  manageTest('a negative account whose amount is cleared saves a plain zero', (
    tester,
  ) async {
    final h = await open(tester, wallet: _revolut(initial: -1));

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Keypad.keyOf('back')));
      await tester.pump();
    }
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = (await h.finance.getAccounts()).single.initialBalance;
    expect(saved, 0);
    expect(saved.isNegative, isFalse);
  });

  manageTest('the start date opens the calendar and takes the day', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byKey(WalletEditorKeys.date));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Jun 15, 2026'), findsOneWidget);
  });

  manageTest('Delete asks first; confirming removes the account', (
    tester,
  ) async {
    final h = await open(tester, wallet: _revolut());

    await tester.tap(scan);
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(find.text('Delete account?'), findsOneWidget);
    expect(
      find.text(
        "Delete 'Revolut'? This won't delete transactions but they might become unassigned.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsNothing);
    expect(await h.finance.getAccounts(), isEmpty);
  });

  manageTest('Delete then Cancel keeps the account', (tester) async {
    final h = await open(tester, wallet: _revolut());

    await tester.tap(scan);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsOneWidget);
    expect(await h.finance.getAccounts(), hasLength(1));
  });

  manageTest('closing an untouched form closes at once', (tester) async {
    await open(tester, wallet: _revolut());

    await tester.tap(find.byType(RoundKey).first);
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsNothing);
  });

  manageTest('a failed save is said in a toast and the screen stays', (
    tester,
  ) async {
    await open(tester, wallet: _revolut(), failing: true);

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text('Error: Something went wrong. Try again.'),
      findsOneWidget,
    );
    expect(find.byType(WalletEditorScreen), findsOneWidget);
  });

  manageTest('a failed delete is said too, and the account stays', (
    tester,
  ) async {
    await open(tester, wallet: _revolut(), failing: true);

    await tester.tap(scan);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Error: Something went wrong. Try again.'),
      findsOneWidget,
    );
    expect(find.byType(WalletEditorScreen), findsOneWidget);
  });

  manageTest('a new name is an edit: closing asks first', (tester) async {
    await open(tester, wallet: _revolut());
    await tester.enterText(find.byKey(WalletEditorKeys.name), 'Revolut Pro');
    await tester.pump();
    await tester.tap(find.byType(RoundKey).first);
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
  });

  manageTest('flipping Default and closing asks first', (tester) async {
    await open(tester, wallet: _revolut());
    await tester.tap(find.byKey(WalletEditorKeys.isDefault));
    await tester.pump();
    await tester.tap(find.byType(RoundKey).first);
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
  });

  manageTest('closing an edited form asks first', (tester) async {
    await open(tester, wallet: _revolut());

    // 500.00 holds two decimals already: a digit would change nothing
    await tester.tap(find.byKey(Keypad.keyOf('back')));
    await tester.pump();
    await tester.tap(find.byType(RoundKey).first);
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsOneWidget);
    expect(find.byType(ConfirmSheet), findsOneWidget);
  });
}
