import 'dart:io';

import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/bank_sync_service.dart'
    show RevolutImportResult;
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/fields_sheet.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/pb_server_sheet.dart';
import 'package:budgetti/features/import/import_preview_screen.dart';
import 'package:budgetti/features/settings/integrations_screen.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketbase/pocketbase.dart';

import 'fixtures/integrations_pump.dart';
import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart' show ensureSqlite;

/// *Integrazioni* (KitImpostazioni.png): three tabs in place of a long page, and
/// every control of the old page in exactly one of them.
void main() {
  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9, 38);

  Finder lampOn() => find.byWidgetPredicate((w) => w is Lamp && w.on);

  /// Everything a signed-in owner with every capture and the backup switched on
  /// can touch, by tab.
  final cloud = [
    l10n.setServer,
    l10n.setSyncNow,
    l10n.setPushEverything,
    l10n.setPullEverything,
    l10n.setDriveConnected,
    l10n.intDriveBackupNow,
    l10n.intDriveRestore,
    l10n.setSpreadsheet,
    l10n.intSheetUpdate,
  ];
  final bank = [
    l10n.intWidiba,
    l10n.setSearchWindow,
    l10n.intReadEmails,
    l10n.intRevolut,
    l10n.intPayPal,
    l10n.intReadNotifications,
    l10n.intStatement,
  ];
  final backup = [
    l10n.setAutoBackupToggle,
    l10n.intBackupTime,
    l10n.intBackupFolder,
    l10n.setExportBackup,
    l10n.setImportBackup,
  ];
  const all = {
    'email_sync_enabled': true,
    'revolut_sync_enabled': true,
    'auto_backup_enabled': true,
  };

  group('three tabs, every control in exactly one', () {
    testWidgets('it opens on Cloud, the first of three', (tester) async {
      await pumpIntegrations(tester);

      expect(find.text(l10n.intTabCloud), findsOneWidget);
      expect(find.text(l10n.intTabBank), findsOneWidget);
      expect(find.text(l10n.intTabBackup), findsOneWidget);
      expect(find.text(l10n.intLastSync), findsOneWidget);
    });

    for (final (name, tab, mine) in [
      ('Cloud', 0, cloud),
      ('Banca', 1, bank),
      ('Backup', 2, backup),
    ]) {
      testWidgets('$name has its own controls and none of the others', (
        tester,
      ) async {
        await pumpIntegrations(
          tester,
          signedIn: true,
          access: true,
          prefs: all,
          tab: tab,
        );

        for (final c in mine) {
          expect(find.text(c), findsOneWidget, reason: '$c is in $name');
        }
        for (final other in [...cloud, ...bank, ...backup]) {
          if (!mine.contains(other)) {
            expect(
              find.text(other),
              findsNothing,
              reason: '$other not in $name',
            );
          }
        }
      });
    }

    testWidgets('without a Google account Cloud offers to connect one, and '
        'the Gmail-fed controls are not there', (tester) async {
      await pumpIntegrations(tester);

      expect(find.text(l10n.setConnectDrive), findsOneWidget);
      expect(find.text(l10n.intDriveRestore), findsNothing);
      await openTab(tester, 1);
      expect(find.text(l10n.intWidiba), findsNothing);
      expect(find.text(l10n.intRevolut), findsOneWidget);
    });

    testWidgets('in Italian: the board\'s words', (tester) async {
      final it = AppLocalizationsIt();
      await pumpIntegrations(tester, locale: const Locale('it'));

      expect(find.text('Integrazioni'), findsOneWidget);
      expect(find.text(it.intTabBank), findsOneWidget);
      expect(find.text('Ultima sincronizzazione'), findsOneWidget);
      expect(find.text('Sincronizza ora'), findsOneWidget);
      expect(find.text('Invia tutto'), findsOneWidget);
      expect(find.text('Scarica tutto'), findsOneWidget);
      await openTab(tester, 1);
      expect(find.text('Cattura spenta'), findsOneWidget);
      await openTab(tester, 2);
      expect(find.text('Backup automatico'), findsOneWidget);
    });
  });

  group('Cloud: the display of the last sync', () {
    testWidgets('never synced: dashes, a word, no lamp', (tester) async {
      await pumpIntegrations(tester);

      expect(find.text(l10n.setNeverSynced), findsOneWidget);
      expect(find.text('––,––'), findsOneWidget);
      expect(lampOn(), findsNothing);
    });

    testWidgets('in step: the time, the day and the sentence', (tester) async {
      await pumpIntegrations(
        tester,
        prefs: {
          'pb_last_sync_ran_at': today.millisecondsSinceEpoch,
          'pb_last_sync_outcome': 'inSync',
        },
      );

      expect(find.text('09:38'), findsOneWidget);
      expect(find.text('Today. Phone and server are in step.'), findsOneWidget);
      expect(lampOn(), findsNothing);
    });

    testWidgets('moved rows: the day and what the run said', (tester) async {
      await pumpIntegrations(
        tester,
        prefs: {
          'pb_last_sync_ran_at': today.millisecondsSinceEpoch,
          'pb_last_sync_outcome': 'changed',
          'pb_last_sync_summary': '↑3 pushed',
        },
      );

      expect(find.text('Today. ↑3 pushed'), findsOneWidget);
      expect(lampOn(), findsNothing);
    });

    for (final (outcome, said) in [
      ('failed', 'Today. It did not go through.'),
      ('expired', 'Session expired. Sign in again.'),
    ]) {
      testWidgets('$outcome lights the lamp and says so', (tester) async {
        await pumpIntegrations(
          tester,
          prefs: {
            'pb_last_sync_ran_at': today.millisecondsSinceEpoch,
            'pb_last_sync_outcome': outcome,
          },
        );

        expect(find.text(said), findsOneWidget);
        expect(lampOn(), findsOneWidget);
      });
    }
  });

  group('Cloud: Change server, a small sheet', () {
    final pocketbase = PocketBase('http://192.168.0.9:8090');

    Future<IntegrationsRig> open(
      WidgetTester tester, {
      Map<String, Object> prefs = const {},
    }) async {
      final rig = await pumpIntegrations(
        tester,
        prefs: prefs,
        overrides: [pocketbaseInstanceProvider.overrideWithValue(pocketbase)],
      );
      await tester.tap(find.byKey(IntegrationKeys.server));
      await tester.pumpAndSettle();
      return rig;
    }

    testWidgets('the row says what is set; the sheet opens on its parts', (
      tester,
    ) async {
      await pumpIntegrations(
        tester,
        prefs: {'pb_server_url': 'http://192.168.1.10:8090'},
      );
      expect(find.text('http://192.168.1.10:8090'), findsOneWidget);

      await tester.tap(find.byKey(IntegrationKeys.server));
      await tester.pumpAndSettle();

      expect(find.text(l10n.intServerTitle), findsOneWidget);
      expect(find.text('192.168.1.10'), findsOneWidget);
      expect(find.text('8090'), findsOneWidget);
    });

    testWidgets('nothing set says so on the row', (tester) async {
      await pumpIntegrations(tester);

      expect(find.text(l10n.setNotConfigured), findsOneWidget);
    });

    testWidgets('saving a host and a port stores the address and the row '
        'follows', (tester) async {
      final rig = await open(tester);

      await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), 'nas.local');
      await tester.enterText(find.byKey(FieldsSheetKeys.field(1)), '8091');
      await tester.pump();
      await tester.tap(find.byKey(FieldsSheetKeys.done));
      await tester.pumpAndSettle();

      expect(rig.prefs.getString('pb_server_url'), 'http://nas.local:8091');
      expect(pocketbase.baseURL, 'http://nas.local:8091');
      expect(find.text('http://nas.local:8091'), findsOneWidget);
    });

    testWidgets('an empty host or port falls back to the defaults', (
      tester,
    ) async {
      final rig = await open(tester);

      await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), '');
      await tester.enterText(find.byKey(FieldsSheetKeys.field(1)), '');
      await tester.pump();
      await tester.tap(find.byKey(FieldsSheetKeys.done));
      await tester.pumpAndSettle();

      expect(
        rig.prefs.getString('pb_server_url'),
        'http://$kDefaultPbHost:$kDefaultPbPort',
      );
    });

    testWidgets('an address is typed as it is: no capital, no autocorrect', (
      tester,
    ) async {
      await open(tester);

      for (var i = 0; i < 2; i++) {
        final field = tester.widget<TextField>(
          find.byKey(FieldsSheetKeys.field(i)),
        );
        expect(field.textCapitalization, TextCapitalization.none);
        expect(field.autocorrect, isFalse);
      }
    });

    testWidgets('letting the sheet go stores nothing', (tester) async {
      final rig = await open(tester);

      await tester.tapAt(const Offset(20, 40)); // the scrim
      await tester.pumpAndSettle();

      expect(find.text(l10n.intServerTitle), findsNothing);
      expect(rig.prefs.getString('pb_server_url'), isNull);
    });
  });

  group('Cloud: the sync keys, each its own direction', () {
    const server = {'pb_server_url': 'http://127.0.0.1:8091'};

    for (final (name, key, expected) in [
      (
        'Sync now',
        IntegrationKeys.syncNow,
        (full: false, pull: true, push: true),
      ),
      (
        'Push everything',
        IntegrationKeys.pushAll,
        (full: true, pull: false, push: true),
      ),
      (
        'Pull everything',
        IntegrationKeys.pullAll,
        (full: true, pull: true, push: false),
      ),
    ]) {
      testWidgets('$name runs $expected', (tester) async {
        final rig = await pumpIntegrations(tester, prefs: server);

        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();

        expect(rig.sync.runs, [expected]);
        expect(find.text('Already in sync'), findsOneWidget);
      });
    }

    testWidgets('with no server set nothing runs and the toast says why', (
      tester,
    ) async {
      final rig = await pumpIntegrations(tester);

      await tester.tap(find.byKey(IntegrationKeys.syncNow));
      await tester.pumpAndSettle();

      expect(rig.sync.runs, isEmpty);
      expect(find.text(l10n.setConfigureServerFirst), findsOneWidget);
    });
  });

  group('Cloud: the spreadsheet, a small sheet', () {
    testWidgets('saving stores the id and the name, the row follows', (
      tester,
    ) async {
      final rig = await pumpIntegrations(tester, signedIn: true);

      await tester.tap(find.text(l10n.setSpreadsheet));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), 'abc123');
      await tester.enterText(find.byKey(FieldsSheetKeys.field(1)), 'Budget');
      await tester.pump();
      await tester.tap(find.byKey(FieldsSheetKeys.done));
      await tester.pumpAndSettle();

      expect(rig.prefs.getString('sheets_spreadsheet_id'), 'abc123');
      expect(rig.prefs.getString('sheets_sheet_name'), 'Budget');
      expect(find.text('Budget'), findsOneWidget);
    });
  });

  group('Banca: a statement is previewed before anything is filed', () {
    const csv = '''
"Conto personale (EUR)",,,,,,,
Data,Descrizione,Categoria,"Denaro in entrata/uscita",Saldo,"Imposte ritenute","Altre imposte",Costi
"23 giu 2026","Pagamento da ROSSI MARIO",Ricarica,"100,00€","100,00€","0,00€","0,00€","0,00€"
"24 giu 2026",Conad,Esercente,"-12,26€","87,74€","0,00€","0,00€","0,00€"
Totale,,,"82,74€",,"0,00€","0,00€","0,00€"
''';

    PendingTransaction draft(String id) => PendingTransaction(
      id: id,
      userId: null,
      gmailMessageId: id,
      source: 'revolut',
      emailSubject: 's',
      emailReceivedAt: DateTime(2026, 6, 24),
      parsedAmount: -12.26,
      parsedDescription: 'Conad',
      parsedDate: DateTime(2026, 6, 24),
      suggestedType: 'expense',
      suggestedCategory: null,
      counterparty: null,
      rawSnippet: '',
      status: 'pending',
      createdAt: DateTime(2026, 6, 24),
      duplicateOfId: null,
      duplicateScore: null,
      duplicateDismissed: false,
    );

    /// Banca with a file picked, the statement row tapped and the file read
    /// (real IO, outside the test clock).
    Future<IntegrationsRig> pickStatement(
      WidgetTester tester, {
      String body = csv,
    }) async {
      final dir = Directory.systemTemp.createTempSync('statement');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/estratto.csv')..writeAsStringSync(body);
      final rig = await pumpIntegrations(tester, tab: 1, pick: file.path);
      // The tap runs in the real zone, or the file read never gets back.
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.intStatement));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      return rig;
    }

    testWidgets('the rows are shown and nothing is filed before the key', (
      tester,
    ) async {
      final rig = await pickStatement(tester);

      expect(find.byType(ImportPreviewScreen), findsOneWidget);
      expect(find.text('Pagamento Da Rossi Mario'), findsOneWidget);
      expect(find.text('Conad'), findsOneWidget);
      expect(find.text('Revolut'), findsOneWidget);
      expect(rig.bank.statementImports, 0);
    });

    testWidgets('closing the preview files nothing and says nothing', (
      tester,
    ) async {
      final rig = await pickStatement(tester);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(ImportPreviewScreen), findsNothing);
      expect(rig.bank.statementImports, 0);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('the key files the statement and the notice offers Review', (
      tester,
    ) async {
      final rig = await pickStatement(tester);
      rig.bank.statementResult = RevolutImportResult(
        drafts: [draft('d1'), draft('d2')],
        duplicates: 1,
        unreadable: 0,
      );

      await tester.tap(find.byKey(ImportKeys.confirm));
      await tester.pumpAndSettle();
      // the screen that pushed the preview carries on in the real zone
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(rig.bank.statementImports, 1);
      expect(find.byType(ImportPreviewScreen), findsNothing);
      expect(find.text('2 to review, 1 already present'), findsOneWidget);
      await tester.tap(find.text(l10n.setReview));
      await tester.pumpAndSettle();
      expect(find.text('the inbox'), findsOneWidget);
    });

    testWidgets('a file with no readable row skips the preview and says so', (
      tester,
    ) async {
      final rig = await pickStatement(tester, body: 'not a statement');

      expect(find.byType(ImportPreviewScreen), findsNothing);
      expect(rig.bank.statementImports, 1);
      expect(find.text(l10n.setNoTransactionsInFile), findsOneWidget);
    });
  });

  group('Banca: the search window', () {
    testWidgets('a preset is stored and the row shows it', (tester) async {
      final rig = await pumpIntegrations(
        tester,
        signedIn: true,
        prefs: {'email_sync_enabled': true},
        tab: 1,
      );
      expect(find.text('7 days'), findsOneWidget);

      await tester.tap(find.text(l10n.setSearchWindow));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(choiceRowKey('30')));
      await tester.pumpAndSettle();

      expect(rig.prefs.getInt('email_sync_window_days'), 30);
      expect(find.text('30 days'), findsOneWidget);
    });

    testWidgets('Custom asks for a number of days', (tester) async {
      final rig = await pumpIntegrations(
        tester,
        signedIn: true,
        prefs: {'email_sync_enabled': true},
        tab: 1,
      );

      await tester.tap(find.text(l10n.setSearchWindow));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(choiceRowKey('custom')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), '45');
      await tester.pump();
      await tester.tap(find.byKey(FieldsSheetKeys.done));
      await tester.pumpAndSettle();

      expect(rig.prefs.getInt('email_sync_window_days'), 45);
    });

    testWidgets('a custom answer that is no number of days changes nothing', (
      tester,
    ) async {
      final rig = await pumpIntegrations(
        tester,
        signedIn: true,
        prefs: {'email_sync_enabled': true},
        tab: 1,
      );

      await tester.tap(find.text(l10n.setSearchWindow));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(choiceRowKey('custom')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), '0');
      await tester.pump();
      await tester.tap(find.byKey(FieldsSheetKeys.done));
      await tester.pumpAndSettle();

      expect(rig.prefs.getInt('email_sync_window_days'), isNull);
    });
  });

  group('Backup: the display of the last backup', () {
    testWidgets('no backup yet: dashes, a word, no lamp', (tester) async {
      await pumpIntegrations(tester, tab: 2);

      expect(find.text(l10n.setLastBackup), findsOneWidget);
      expect(find.text(l10n.setNeverBackedUp), findsOneWidget);
      expect(find.text('––,––'), findsOneWidget);
      expect(lampOn(), findsNothing);
    });

    testWidgets('a good run: its time and day', (tester) async {
      await pumpIntegrations(
        tester,
        prefs: {
          'last_auto_backup_timestamp': DateTime(
            now.year,
            now.month,
            now.day,
            2,
          ).millisecondsSinceEpoch,
        },
        tab: 2,
      );

      expect(find.text('02:00'), findsOneWidget);
      expect(find.text('Today, succeeded.'), findsOneWidget);
      expect(lampOn(), findsNothing);
    });

    testWidgets('a failed run says so and lights the lamp', (tester) async {
      await pumpIntegrations(
        tester,
        prefs: {'last_auto_backup_error': 'disk full'},
        tab: 2,
      );

      expect(find.text('Backup failed: disk full'), findsOneWidget);
      expect(lampOn(), findsOneWidget);
    });

    testWidgets('Time and Folder only while the automatic backup is on', (
      tester,
    ) async {
      await pumpIntegrations(tester, tab: 2);
      expect(find.text(l10n.intBackupTime), findsNothing);

      await tester.tap(find.byKey(IntegrationKeys.autoBackup));
      await tester.pumpAndSettle();

      expect(find.text(l10n.intBackupTime), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);
      expect(find.text(l10n.intFolderDefault), findsOneWidget);
    });
  });
}
