import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/features/settings/wallet_editor_screen.dart';
import 'package:budgetti/features/settings/wallets_screen.dart';
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/manage_pump.dart';

Account _account(
  String id,
  String name,
  double balance, {
  bool isDefault = false,
  DateTime? since,
}) => Account(
  id: id,
  name: name,
  balance: balance,
  initialBalance: balance,
  currency: 'EUR',
  providerName: 'Local',
  isDefault: isDefault,
  initialBalanceDate: since,
);

Future<void> _seed(FinanceService finance) async {
  await finance.addAccount(
    _account('w', 'Widiba', 9240.10, isDefault: true, since: DateTime(2026, 1)),
  );
  await finance.addAccount(
    _account('r', 'Revolut', 2180.22, since: DateTime(2026, 1)),
  );
  await finance.addAccount(_account('c', 'Contanti', 750));
}

/// *Conti* (KitImpostazioni.png): the sum of the accounts on the display, a row
/// each with its balance and what it is since, the star that marks the default,
/// a touch on the row to edit it. Deleting lives inside the editor, not here.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  manageTest('the display says how many accounts and what they add up to', (
    tester,
  ) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);

    expect(find.text('Accounts'), findsOneWidget); // the head
    expect(find.text('Balance across 3 accounts'), findsOneWidget);
    // 9,240.10 + 2,180.22 + 750.00, the figure with its cents
    expect(find.text('12,170.32'), findsOneWidget);
  });

  manageTest('one account reads "Balance on 1 account"', (tester) async {
    await pumpManage(
      tester,
      screen: const WalletsScreen(),
      seed: (f) => f.addAccount(_account('w', 'Widiba', 10, isDefault: true)),
    );

    expect(find.text('Balance on 1 account'), findsOneWidget);
  });

  manageTest('a row: name, balance, and since when (default first)', (
    tester,
  ) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);

    expect(find.text('Widiba'), findsOneWidget);
    expect(find.text('9,240.10'), findsOneWidget);
    expect(find.text('Default, from Jan 1, 2026'), findsOneWidget);
    expect(find.text('From Jan 1, 2026'), findsOneWidget);
    // no start date: all the transactions count
    expect(find.text('All transactions'), findsOneWidget);
  });

  manageTest('in Italian, the board\'s words', (tester) async {
    await pumpManage(
      tester,
      screen: const WalletsScreen(),
      seed: _seed,
      locale: const Locale('it'),
    );

    expect(find.text('Conti'), findsOneWidget);
    expect(find.text('Saldo su 3 conti'), findsOneWidget);
    expect(find.text('Predefinito, dal 1 gen 2026'), findsOneWidget);
    expect(find.text('Dal 1 gen 2026'), findsOneWidget);
    expect(find.text('Tutti i movimenti'), findsOneWidget);
  });

  manageTest('the star makes an account the default, and only one is', (
    tester,
  ) async {
    final h = await pumpManage(
      tester,
      screen: const WalletsScreen(),
      seed: _seed,
    );

    await tester.tap(find.byKey(WalletKeys.star('r')));
    await tester.pumpAndSettle();

    final rows = {for (final a in await h.finance.getAccounts()) a.id: a};
    expect(rows['r']!.isDefault, isTrue);
    expect(rows['w']!.isDefault, isFalse);
    expect(find.text('Default, from Jan 1, 2026'), findsOneWidget);
    // the one that is now default is the Revolut row
    expect(
      find.descendant(
        of: find.byKey(WalletKeys.row('r')),
        matching: find.text('Default, from Jan 1, 2026'),
      ),
      findsOneWidget,
    );
  });

  manageTest('the star of the default account changes nothing', (tester) async {
    final h = await pumpManage(
      tester,
      screen: const WalletsScreen(),
      seed: _seed,
    );

    await tester.tap(find.byKey(WalletKeys.star('w')));
    await tester.pumpAndSettle();

    expect(
      (await h.finance.getAccounts()).singleWhere((a) => a.isDefault).id,
      'w',
    );
  });

  manageTest('a row opens the editor on that account', (tester) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);

    await tester.tap(find.byKey(WalletKeys.row('r')));
    await tester.pumpAndSettle();

    expect(find.byType(WalletEditorScreen), findsOneWidget);
    expect(find.text('Edit account'), findsOneWidget);
    expect(find.text('Revolut'), findsWidgets);
  });

  manageTest('the plus opens an empty editor', (tester) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);

    await tester.tap(find.byKey(WalletKeys.add));
    await tester.pumpAndSettle();

    expect(find.text('New account'), findsOneWidget);
  });

  manageTest('nothing on the list deletes an account', (tester) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);

    expect(find.byType(Dismissible), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  manageTest('no account yet: a word and a way to add one', (tester) async {
    await pumpManage(
      tester,
      screen: const WalletsScreen(),
      // an empty database would seed its defaults on the first read
      overrides: [
        accountsProvider.overrideWith((ref) => Stream.value(const <Account>[])),
      ],
    );

    expect(find.text('No accounts yet'), findsOneWidget);
    await tester.tap(find.byKey(WalletKeys.addEmpty));
    await tester.pumpAndSettle();
    expect(find.text('New account'), findsOneWidget);
  });

  manageTest('the default star is dark, the others outlined (no colour)', (
    tester,
  ) async {
    await pumpManage(tester, screen: const WalletsScreen(), seed: _seed);
    final t = StrumentoTokens.light;

    final amber = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(WalletKeys.star('w')),
        matching: find.byType(Icon),
      ),
    );
    expect(amber.icon, Icons.star);
    expect(amber.color, t.amber);
    final outline = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(WalletKeys.star('r')),
        matching: find.byType(Icon),
      ),
    );
    expect(outline.icon, Icons.star_border);
  });
}
