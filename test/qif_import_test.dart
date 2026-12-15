import 'dart:io';

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/features/import/import_preview_screen.dart';
import 'package:budgetti/features/settings/settings_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/integrations_pump.dart' show FakePicker;
import 'fixtures/load_geist.dart';

class _Auth extends Fake implements AuthService {}

/// Records what the owner's key wrote.
class _Finance extends Fake implements FinanceService {
  final added = <Transaction>[];
  bool fail = false;

  @override
  Future<void> addTransactions(List<Transaction> transactions) async {
    if (fail) throw StateError('disk full');
    added.addAll(transactions);
  }
}

/// A Quicken file from Settings: the preview first, the write on the amber key.
void main() {
  setUpAll(loadGeist);

  final en = AppLocalizationsEn();
  const qif = [
    '!Type:Bank',
    'D20/08/2026',
    'T-61.30',
    'PESSELUNGA MILANO',
    '^',
    'D19/08/2026',
    'T-58.00',
    'PVEGA CARBURANTI',
    '^',
  ];

  late _Finance finance;

  /// Settings, the Quicken tile tapped and the file chosen and read (real IO).
  Future<void> openPreview(WidgetTester tester, {String name = 'a.qif'}) async {
    final dir = Directory.systemTemp.createTempSync('qif');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/$name')..writeAsStringSync(qif.join('\n'));
    FilePicker.platform = FakePicker(file.path);
    finance = _Finance();
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authServiceProvider.overrideWithValue(_Auth()),
          financeServiceProvider.overrideWithValue(finance),
          userProfileProvider.overrideWith((ref) async => {'username': 'M'}),
          categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
          tagsProvider.overrideWith((ref) => Stream.value(<Tag>[])),
          accountsProvider.overrideWith(
            (ref) => Stream.value([
              Account(
                id: 'a1',
                name: 'Widiba',
                balance: 0,
                currency: 'EUR',
                providerName: 'Widiba',
                isDefault: true,
              ),
            ]),
          ),
          pivaProfileProvider.overrideWith((ref) => Stream.value(null)),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(name: 'EUR', locale: 'en'),
          ),
          categoryIconCacheProvider.overrideWithValue(const {}),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text(en.setImportQuicken));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('the file is shown first and nothing is written before the key', (
    tester,
  ) async {
    await openPreview(tester);

    expect(find.byType(ImportPreviewScreen), findsOneWidget);
    expect(find.text('Esselunga Milano'), findsOneWidget);
    expect(find.text('Vega Carburanti'), findsOneWidget);
    expect(find.text(en.importCaptionQif('−€119.30')), findsOneWidget);
    expect(finance.added, isEmpty);
  });

  testWidgets('the key writes the rows that are left into the account and '
      'a plain notice says how many', (tester) async {
    await openPreview(tester);
    await tester.drag(find.byType(Dismissible).first, const Offset(-600, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ImportKeys.confirm));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(finance.added.map((t) => t.description), ['VEGA CARBURANTI']);
    expect(finance.added.single.accountId, 'a1');
    expect(find.byType(ImportPreviewScreen), findsNothing);
    expect(find.text(en.importSuccess(1)), findsOneWidget);
    // a notice that needs no decision: no key on it
    expect(find.byType(SnackBarAction), findsNothing);
  });

  testWidgets('closing the preview writes nothing', (tester) async {
    await openPreview(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(ImportPreviewScreen), findsNothing);
    expect(finance.added, isEmpty);
  });

  testWidgets('a write that fails is said and the preview stays', (
    tester,
  ) async {
    await openPreview(tester);
    finance.fail = true;

    await tester.tap(find.byKey(ImportKeys.confirm));
    await tester.pumpAndSettle();

    expect(find.byType(ImportPreviewScreen), findsOneWidget);
    expect(find.textContaining('Error importing'), findsOneWidget);
    expect(find.text(en.importSuccess(2)), findsNothing);
  });
}
