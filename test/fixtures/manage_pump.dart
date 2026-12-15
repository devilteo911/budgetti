import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'piva_form_pump.dart' show ensureSqlite;

export 'piva_form_pump.dart' show ensureSqlite;

/// A [FinanceService] whose every write of an account, a category or a tag
/// fails: the "a failed save is said and the screen stays" cases.
class FailingFinance extends FinanceService {
  FailingFinance(super.db, super.userId);

  static Never _fail() => throw StateError('disk full');

  @override
  Future<void> addAccount(Account account) async => _fail();
  @override
  Future<void> updateAccount(Account account) async => _fail();
  @override
  Future<void> deleteAccount(String id) async => _fail();
  @override
  Future<void> addCategory(Category category) async => _fail();
  @override
  Future<void> updateCategory(Category category) async => _fail();
  @override
  Future<void> deleteCategory(String id) async => _fail();
  @override
  Future<void> addTag(Tag tag) async => _fail();
  @override
  Future<void> updateTag(Tag tag) async => _fail();
  @override
  Future<void> deleteTag(String id) async => _fail();
}

/// A settings screen (Conti, Categorie, Tag and their editors) on the test phone
/// (384 × 853 dp at 2.8125) over the real [FinanceService] on an in-memory
/// database, so a test reads what a save wrote from the tables. [seed] runs first,
/// inside the real async zone, on a service that works even when [failing]
/// makes the screen's own one throw. The screen sits on a base route, so an editor that
/// is pushed (or closes) has something under it.
Future<({FinanceService finance})> pumpManage(
  WidgetTester tester, {
  required Widget screen,
  Future<void> Function(FinanceService finance)? seed,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
  bool failing = false,
}) async {
  ensureSqlite();
  final db = AppDatabase.forExecutor(NativeDatabase.memory());
  addTearDown(db.close);
  final plain = FinanceService(db, 'u');
  final finance = failing ? FailingFinance(db, 'u') : plain;
  if (seed != null) await tester.runAsync(() => seed(plain));
  tester.view
    ..physicalSize = const Size(384, 853) * 2.8125
    ..devicePixelRatio = 2.8125;
  addTearDown(tester.view.reset);

  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        financeServiceProvider.overrideWithValue(finance),
        currentUserIdProvider.overrideWithValue('u'),
        ...overrides,
        userProfileProvider.overrideWith((ref) async => null),
        currencyProvider.overrideWithValue(
          NumberFormat.simpleCurrency(
            name: 'EUR',
            locale: locale.languageCode == 'it' ? 'it_IT' : 'en_US',
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: key,
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: Text('base'))),
      ),
    ),
  );
  await tester.pumpAndSettle();
  key.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
  await tester.pumpAndSettle();
  return (finance: finance);
}

/// A widget test of a settings screen. Drift closes the stream of a watched query
/// on a zero-length timer once its widget is gone, and the framework fails a test
/// that ends with one pending: take the tree down and let it fire first.
void manageTest(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    });
