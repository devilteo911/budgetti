import 'dart:io';

import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/fields_sheet.dart'
    show FieldsSheetKeys;
import 'package:budgetti/features/dashboard/dashboard_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/account.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart' show ensureSqlite;

/// The Home's failed and empty states (KitStati, *Errore* and *Vuoto*): the
/// error card with its way to try again, and the word with the way to the first
/// account.
void main() {
  final en = AppLocalizationsEn();

  /// The Home over a database whose accounts read [accounts] (a stream).
  Future<int Function()> pumpHome(
    WidgetTester tester,
    Stream<List<Account>> Function() accounts,
  ) async {
    await loadGeist();
    ensureSqlite();
    SharedPreferences.setMockInitialValues({'notifications_enabled': false});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        // a failed read is not retried by itself: the card's key is the retry
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          financeServiceProvider.overrideWithValue(FinanceService(db, 'u')),
          accountsProvider.overrideWith((ref) {
            reads++;
            return accounts();
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => reads;
  }

  testWidgets('a failed read: the card, what is safe, and Retry reads again', (
    tester,
  ) async {
    final reads = await pumpHome(
      tester,
      () => Stream.error(StateError('disk')),
    );

    expect(find.text(en.errSomething), findsOneWidget);
    expect(find.text(en.errSafe), findsOneWidget);
    expect(find.textContaining('disk'), findsNothing);
    final before = reads();

    await tester.tap(find.text(en.commonRetry));
    await tester.pumpAndSettle();
    expect(reads(), greaterThan(before));
  });

  testWidgets('a server that does not answer offers to change it', (
    tester,
  ) async {
    await pumpHome(tester, () => Stream.error(const SocketException('x')));

    expect(find.text(en.errServerUnreachable), findsOneWidget);
    await tester.tap(find.text(en.errChangeServer));
    await tester.pumpAndSettle();
    // the sheet of host and port is open over the card
    expect(find.byKey(FieldsSheetKeys.field(0)), findsOneWidget);
  });

  testWidgets('no account: the word and the way to the first one', (
    tester,
  ) async {
    await pumpHome(tester, () => Stream.value(const <Account>[]));

    expect(find.text(en.dashNoAccounts), findsOneWidget);
    expect(find.text(en.setNewWallet), findsOneWidget);
  });
}
