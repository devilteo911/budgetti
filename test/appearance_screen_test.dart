import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/settings/appearance_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/load_geist.dart';

/// Aspetto, as the board draws it: a preview, brightness, language and the AMOLED
/// switch. No palette, no Monet, no glass.
void main() {
  setUpAll(() async {
    await loadGeist();
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    String language = 'it',
  }) async {
    SharedPreferences.setMockInitialValues({'ui_language': language, ...prefs});
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // The app's own wiring: the language and the brightness follow the settings.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(themeSettingsProvider);
            return MaterialApp(
              locale: ref.watch(localeSettingsProvider).resolve(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.buildTheme(brightness: Brightness.light),
              darkTheme: AppTheme.buildTheme(
                brightness: Brightness.dark,
                amoled: settings.amoled,
              ),
              themeMode: settings.mode,
              home: AppearanceScreen(today: DateTime(2026, 12, 14)),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('what the screen offers', () {
    testWidgets(
      'Italian: the preview, brightness, language and the AMOLED switch, as the board',
      (tester) async {
        await pump(tester);

        for (final text in [
          'Aspetto',
          'Anteprima',
          '1.216',
          '€',
          'liberi a dicembre',
          'Luminosità',
          'Chiaro',
          'Scuro',
          'Lingua',
          'Italiano',
          'English',
          'Nero AMOLED',
          'Sfondo nero puro in modalità scura',
        ]) {
          expect(find.text(text), findsWidgets, reason: text);
        }
        expect(find.text('Sistema'), findsNWidgets(2)); // one per slider
      },
    );

    testWidgets('English: the same, in English', (tester) async {
      await pump(tester, language: 'en');

      for (final text in [
        'Appearance',
        'Preview',
        '1,216',
        'free in December',
        'Brightness',
        'Light',
        'Dark',
        'Language',
        'Italiano',
        'English',
        'AMOLED black',
        'Pure black background in dark mode',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    for (final language in ['it', 'en']) {
      testWidgets(
        '[$language] no palette, no Monet, no liquid glass is left to choose',
        (tester) async {
          await pump(tester, language: language);

          for (final gone in [
            'Tavolozza',
            'Palette',
            'Monet',
            'Vetro liquido',
            'Liquid glass',
            'Effetti',
            'Effects',
          ]) {
            expect(find.text(gone), findsNothing, reason: gone);
          }
          expect(find.byIcon(Icons.wallpaper), findsNothing);
          // AMOLED only, and the kit's switch, not Material's
          expect(find.byType(InstrumentSwitch), findsOneWidget);
          expect(find.byType(Switch), findsNothing);
          expect(find.byType(SwitchListTile), findsNothing);
        },
      );
    }
  });

  group('what it changes', () {
    testWidgets('a brightness word sets the mode, and the screen follows', (
      tester,
    ) async {
      final container = await pump(
        tester,
        prefs: {'theme_brightness': 'light', 'theme_amoled': false},
      );
      expect(container.read(themeSettingsProvider).mode, ThemeMode.light);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        StrumentoTokens.light.body,
      );

      await tester.tap(find.text('Scuro'));
      await tester.pumpAndSettle();

      expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        StrumentoTokens.dark.body,
      );
    });

    testWidgets(
      'a language word sets the language, and the words change at once',
      (tester) async {
        final container = await pump(tester);

        await tester.tap(find.text('English'));
        await tester.pumpAndSettle();

        expect(container.read(localeSettingsProvider).language, 'en');
        expect(find.text('Brightness'), findsOneWidget);
        expect(find.text('Luminosità'), findsNothing);
      },
    );

    testWidgets('the AMOLED switch turns the dark body pure black', (
      tester,
    ) async {
      final container = await pump(
        tester,
        prefs: {'theme_brightness': 'dark', 'theme_amoled': false},
      );
      expect(container.read(themeSettingsProvider).amoled, isFalse);

      // the whole row turns it, as in Preferenze
      await tester.tap(find.byType(InstrumentRow));
      await tester.pumpAndSettle();

      expect(container.read(themeSettingsProvider).amoled, isTrue);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        const Color(0xFF000000),
      );
    });
  });

  group('a phone that had a palette and glass chosen', () {
    testWidgets(
      'opens on the plain theme without error, keeping its brightness and AMOLED',
      (tester) async {
        final container = await pump(
          tester,
          prefs: {
            'theme_palette': 'dynamic',
            'theme_glass': true,
            'theme_brightness': 'light',
            'theme_amoled': false,
          },
        );

        expect(tester.takeException(), isNull);
        expect(container.read(themeSettingsProvider).mode, ThemeMode.light);
        expect(container.read(themeSettingsProvider).amoled, isFalse);
        expect(
          Theme.of(
            tester.element(find.byType(Scaffold)),
          ).scaffoldBackgroundColor,
          StrumentoTokens.light.body,
        );
      },
    );
  });
}
