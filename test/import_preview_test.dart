import 'dart:async';

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/import/import_preview_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

/// The preview of an import (`KitStati.png`, *Importa da Quicken*): what the file
/// holds, where it goes, and nothing written before the amber key.
void main() {
  setUpAll(loadGeist);

  final year = DateTime.now().year;
  final rows = [
    ImportRow(
      id: 'r1',
      description: 'ESSELUNGA MILANO',
      date: DateTime(year, 1, 3),
      amount: -61.30,
      category: 'Groceries',
    ),
    ImportRow(
      id: 'r2',
      description: 'VEGA CARBURANTI',
      date: DateTime(year, 1, 2),
      amount: -58.00,
    ),
    ImportRow(
      id: 'r3',
      description: 'Stipendio',
      date: DateTime(year, 1, 1),
      amount: 1200,
    ),
  ];
  Account account(String id, String name, {bool isDefault = false}) => Account(
    id: id,
    name: name,
    balance: 0,
    initialBalance: 0,
    currency: 'EUR',
    providerName: name,
    isDefault: isDefault,
  );
  final accounts = [
    account('a1', 'Contanti'),
    account('a2', 'Widiba', isDefault: true),
  ];

  /// A launcher that pushes the preview and keeps what it answered.
  Future<Future<bool?> Function()> pump(
    WidgetTester tester, {
    required Future<void> Function(List<ImportRow>, String?) onConfirm,
    List<ImportRow>? shown,
    List<Account>? withAccounts,
    String? fixedAccount,
    String locale = 'en',
  }) async {
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    Future<bool?>? answer;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          accountsProvider.overrideWith(
            (ref) => Stream.value(withAccounts ?? accounts),
          ),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(name: 'EUR', locale: locale),
          ),
          categoryIconCacheProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => answer = Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => ImportPreviewScreen(
                    rows: shown ?? rows,
                    fixedAccount: fixedAccount,
                    onConfirm: onConfirm,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => answer!;
  }

  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  group('Quicken: the preview before anything is written', () {
    testWidgets('says how many rows, what they add up to, where they go', (
      tester,
    ) async {
      await pump(tester, onConfirm: (_, _) async {});

      expect(find.text(en.importPreviewTitle), findsOneWidget);
      expect(find.text(en.importFoundLabel), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      // −61,30 − 58,00 + 1200 = 1080,70: a total that is not a loss has no sign
      expect(find.text(en.importCaptionQif('€1,080.70')), findsOneWidget);
      expect(find.text(en.importToWallet), findsOneWidget);
      expect(find.text('Widiba'), findsOneWidget); // the default account
      expect(find.text(en.importConfirm), findsOneWidget);
    });

    testWidgets('lists the rows: a name in words, its day, what it came to', (
      tester,
    ) async {
      await pump(tester, onConfirm: (_, _) async {});

      expect(find.text('Esselunga Milano'), findsOneWidget);
      expect(find.text('Vega Carburanti'), findsOneWidget);
      expect(find.text('3 January'), findsOneWidget);
      expect(find.text('−61.30'), findsOneWidget);
      expect(find.text('+1,200.00'), findsOneWidget);
    });

    testWidgets('a loss reads with the minus sign, in Italian too', (
      tester,
    ) async {
      await pump(
        tester,
        locale: 'it',
        shown: rows.take(2).toList(),
        onConfirm: (_, _) async {},
      );

      expect(find.text(it.importFoundLabel), findsOneWidget);
      expect(find.text(it.importCaptionQif('−119,30 €')), findsOneWidget);
      expect(find.text('Importa nel conto'), findsOneWidget);
      expect(find.text('Conferma importazione'), findsOneWidget);
      expect(find.text('3 gennaio'), findsOneWidget);
    });

    testWidgets('nothing is written until the key, whatever else is touched', (
      tester,
    ) async {
      var writes = 0;
      await pump(tester, onConfirm: (_, _) async => writes++);

      await tester.tap(find.byKey(ImportKeys.account));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(choiceRowKey('a1')));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(ImportKeys.row('r1')),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();

      expect(writes, 0);
    });

    testWidgets('a swipe takes a row off and the display follows', (
      tester,
    ) async {
      List<ImportRow>? kept;
      await pump(tester, onConfirm: (k, _) async => kept = k);

      await tester.drag(
        find.byKey(ImportKeys.row('r2')),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ImportKeys.row('r2')), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(find.text(en.importCaptionQif('€1,138.70')), findsOneWidget);
      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();
      expect(kept!.map((r) => r.id), ['r1', 'r3']);
    });

    testWidgets('the account is the one chosen, and the key writes it', (
      tester,
    ) async {
      String? into;
      await pump(tester, onConfirm: (_, a) async => into = a);

      await tester.tap(find.byKey(ImportKeys.account));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(choiceRowKey('a1')));
      await tester.pumpAndSettle();
      expect(find.text('Contanti'), findsOneWidget);
      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();

      expect(into, 'a1');
    });

    testWidgets('the key writes the default account when none was chosen and '
        'closes the screen answering yes', (tester) async {
      String? into;
      final answer = await pump(tester, onConfirm: (_, a) async => into = a);

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();

      expect(into, 'a2');
      expect(find.byType(ImportPreviewScreen), findsNothing);
      expect(await answer(), isTrue);
    });

    testWidgets('a failed write is said and the screen stays for another try', (
      tester,
    ) async {
      var fail = true;
      var writes = 0;
      await pump(
        tester,
        onConfirm: (_, _) async {
          writes++;
          if (fail) throw StateError('disk full');
        },
      );

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();
      expect(find.byType(ImportPreviewScreen), findsOneWidget);
      expect(find.textContaining('Error importing'), findsOneWidget);

      fail = false;
      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();
      expect(writes, 2);
      expect(find.byType(ImportPreviewScreen), findsNothing);
    });

    testWidgets('while the write runs the screen cannot be left', (
      tester,
    ) async {
      final done = Completer<void>();
      final answer = await pump(tester, onConfirm: (_, _) => done.future);

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pump();
      // the cross does nothing, and neither does Back
      // (the key's spinner never settles: pump a while instead)
      await tester.tap(find.byType(RoundKey).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ImportPreviewScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ImportPreviewScreen), findsOneWidget);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ImportPreviewScreen), findsNothing);
      expect(await answer(), isTrue);
    });

    testWidgets('with every row taken off there is nothing to confirm', (
      tester,
    ) async {
      var writes = 0;
      await pump(
        tester,
        shown: [rows.first],
        onConfirm: (_, _) async => writes++,
      );

      await tester.drag(
        find.byKey(ImportKeys.row('r1')),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(writes, 0);
    });

    testWidgets('with no account at all nothing is written and it is said', (
      tester,
    ) async {
      var writes = 0;
      await pump(
        tester,
        withAccounts: const [],
        onConfirm: (_, _) async => writes++,
      );

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();

      expect(writes, 0);
      expect(find.text(en.importSelectWalletError), findsOneWidget);
    });
  });

  group('a statement: the preview of what lands in the inbox', () {
    testWidgets('the tile says where, the rows stay and the caption says why', (
      tester,
    ) async {
      List<ImportRow>? kept;
      String? into = 'unset';
      await pump(
        tester,
        fixedAccount: 'Revolut',
        onConfirm: (k, a) async {
          kept = k;
          into = a;
        },
      );

      expect(find.text('Revolut'), findsOneWidget);
      expect(find.text(en.importCaptionStatement('€1,080.70')), findsOneWidget);
      // no chooser, no swipe
      await tester.tap(find.byKey(ImportKeys.account));
      await tester.pumpAndSettle();
      expect(find.text(en.importSelectWalletTitle), findsNothing);
      expect(find.byType(Dismissible), findsNothing);

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();
      expect(kept!.length, 3);
      expect(into, isNull);
    });
  });
}
