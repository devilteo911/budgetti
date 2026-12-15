import 'dart:async';

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/settings/settings_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/piva.dart' show PivaProfileData;
import 'package:budgetti/models/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fixtures/load_geist.dart';

class _Auth extends Fake implements AuthService {
  var signedOut = 0;

  @override
  Future<void> logout() async => signedOut++;
}

List<Category> _categories(int n) => [
  for (var i = 0; i < n; i++)
    Category(
      id: 'c$i',
      userId: 'u',
      name: 'Cat $i',
      iconCode: 0,
      colorHex: 0,
      type: i.isEven ? 'expense' : 'income',
    ),
];

List<Tag> _tags(int n) => [
  for (var i = 0; i < n; i++)
    Tag(id: 't$i', userId: 'u', name: 'tag$i', colorHex: 0),
];

List<Account> _accounts(int n) => [
  for (var i = 0; i < n; i++)
    Account(
      id: 'a$i',
      name: 'Conto $i',
      balance: 0,
      currency: 'EUR',
      providerName: '',
    ),
];

const _profile = PivaProfileData(
  atecoCode: '62.01',
  coefficient: 67,
  startYear: 2020,
  startupRate: false,
  fundType: 'gestione_separata',
  fundName: '',
  subjectiveRate: 0,
  integrativeRate: 0,
  minSubjective: 0,
  minIntegrative: 0,
  inpsReduction: false,
  incomeCategories: ['Freelance'],
);

/// *Impostazioni* (KitImpostazioni.png): the profile on top, the four counts of
/// what the owner keeps (categories, tags, accounts, Partita IVA) and the list of
/// subpages. The counts follow the data; each tile and row goes where it says.
void main() {
  setUpAll(loadGeist);

  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  late GoRouter router;
  late _Auth auth;
  late StreamController<List<Category>> categories;

  /// The screen at the root of a router that knows every subpage by name.
  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    int tags = 4,
    int accounts = 4,
    PivaProfileData? piva = _profile,
    bool ready = true,
    Map<String, dynamic>? profile = const {
      'username': 'Marta',
      'email': 'marta@example.test',
    },
  }) async {
    auth = _Auth();
    categories = StreamController<List<Category>>();
    addTearDown(categories.close);
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
        for (final path in [
          '/settings/profile',
          '/settings/appearance',
          '/settings/preferences',
          '/settings/integrations',
          '/settings/categories',
          '/settings/tags',
          '/settings/wallets',
          '/piva',
        ])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(body: Text('at $path')),
          ),
      ],
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          userProfileProvider.overrideWith((ref) async => profile),
          categoriesProvider.overrideWith((ref) => categories.stream),
          // not ready: the streams have said nothing yet
          tagsProvider.overrideWith(
            (ref) => ready
                ? Stream.value(_tags(tags))
                : StreamController<List<Tag>>().stream,
          ),
          accountsProvider.overrideWith(
            (ref) => ready
                ? Stream.value(_accounts(accounts))
                : StreamController<List<Account>>().stream,
          ),
          pivaProfileProvider.overrideWith(
            (ref) => ready
                ? Stream.value(piva)
                : StreamController<PivaProfileData?>().stream,
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    if (ready) categories.add(_categories(12));
    await tester.pumpAndSettle();
  }

  testWidgets('the profile on top says the name and the e-mail', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Marta'), findsOneWidget);
    expect(find.text('marta@example.test'), findsOneWidget);
    expect(find.text('M'), findsOneWidget, reason: 'the letter on the disc');
  });

  testWidgets('with no name stored the user is "User"', (tester) async {
    await pump(tester, profile: {'username': '', 'email': ''});

    expect(find.text(en.authUser), findsOneWidget);
  });

  testWidgets('a root has no back key', (tester) async {
    await pump(tester);

    expect(find.byType(InstrumentHeader), findsOneWidget);
    expect(find.byType(RoundKey), findsNothing);
  });

  group('the counts', () {
    testWidgets('are the rows the owner keeps', (tester) async {
      await pump(tester, tags: 4, accounts: 3);

      expect(find.text('12'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('follow the data as it changes', (tester) async {
      await pump(tester);
      expect(find.text('12'), findsOneWidget);

      categories.add(_categories(13));
      await tester.pumpAndSettle();

      expect(find.text('13'), findsOneWidget);
      expect(find.text('12'), findsNothing);
    });

    testWidgets('a count not in yet is a dash, never a zero', (tester) async {
      await pump(tester, ready: false);

      // the three counts and the Partita IVA tile: no figure, and not "Da
      // impostare" either, which would say there is no profile
      expect(find.text('—'), findsNWidgets(4));
      expect(find.text('0'), findsNothing);
      expect(find.text(en.setPivaNotSet), findsNothing);
    });

    testWidgets('an empty list is a real zero', (tester) async {
      await pump(tester, tags: 0);

      expect(find.text('0'), findsOneWidget);
    });
  });

  group('Partita IVA', () {
    testWidgets('with a profile it says the regime', (tester) async {
      await pump(tester);

      expect(find.text('Forfettario'), findsOneWidget);
    });

    testWidgets('without one it invites to set it up', (tester) async {
      await pump(tester, piva: null);

      expect(find.text('Forfettario'), findsNothing);
      expect(find.text(en.setPivaNotSet), findsOneWidget);
    });
  });

  group('each tile and row goes where it says', () {
    for (final (label, path) in [
      ('Categories', '/settings/categories'),
      ('Tags', '/settings/tags'),
      ('Accounts', '/settings/wallets'),
      ('Partita IVA', '/piva'),
      ('Appearance', '/settings/appearance'),
      ('Preferences', '/settings/preferences'),
      ('Integrations & Backup', '/settings/integrations'),
      ('Marta', '/settings/profile'),
    ]) {
      testWidgets('$label → $path', (tester) async {
        await pump(tester);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();

        expect(find.text('at $path'), findsOneWidget);
      });
    }
  });

  group('the list matches the board', () {
    testWidgets('in English', (tester) async {
      await pump(tester);

      for (final text in [
        en.setAppearance,
        en.setAppearanceSubtitle,
        en.setPreferences,
        'Currency, notifications',
        en.setIntegrationsBackup,
        'Server, bank, backup',
        en.setSourceCode,
        en.setSourceCodeSubtitle,
        en.setSignOut,
        en.setImportQuicken,
        en.setImportQuickenSubtitle,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('in Italian', (tester) async {
      await pump(tester, locale: const Locale('it'));

      for (final text in [
        'Impostazioni',
        'Categorie',
        'Tag',
        'Conti',
        'Partita IVA',
        'Importa da Quicken',
        'Un file .qif',
        'Aspetto',
        'Tema e lingua',
        'Preferenze',
        'Valuta, notifiche',
        'Integrazioni e backup',
        'Server, banca, backup',
        'Codice sorgente',
        'Si apre su GitHub',
        'Esci',
      ]) {
        expect(find.text(text), findsAtLeastNWidgets(1), reason: text);
      }
      expect(it.setSettings, 'Impostazioni');
    });
  });

  testWidgets('Esci signs out', (tester) async {
    await pump(tester);

    await tester.tap(find.text(en.setSignOut));
    await tester.pumpAndSettle();

    expect(auth.signedOut, 1);
  });
}
