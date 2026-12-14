import 'dart:convert';
import 'dart:io';

import 'package:budgetti/core/constants/category_icons.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/features/settings/widgets/category_editor_modal.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// The category editor's icon picker names its groups in the app's language.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final category = Category(
    id: 'c1',
    userId: 'u',
    name: 'Bills',
    iconCode: Icons.receipt_long.codePoint,
    colorHex: 0xFF2196F3,
    type: 'expense',
  );

  Future<void> openEditor(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.buildTheme(palette: AppPalette.values.first, brightness: Brightness.dark),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: CategoryEditorModal(category: category, onSave: (_) {})),
      ),
    ));
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();
    await tester.runAsync(GoogleFonts.pendingFonts);
  }

  // The first group's header, as the picker shows it (upper-cased).
  for (final (tag, locale, header, other) in [
    ('it', const Locale('it'), 'PIÙ COMUNI', 'COMMON'),
    ('en', const Locale('en'), 'COMMON', 'PIÙ COMUNI'),
  ]) {
    testWidgets('[$tag] the icon picker names its first group in the app language', (tester) async {
      await openEditor(tester, locale);

      expect(find.text(header), findsOneWidget);
      expect(find.text(other), findsNothing);
    });
  }

  // Every group, in picker order, as each language names it.
  for (final (tag, l10n, names) in [
    (
      'it',
      AppLocalizationsIt(),
      ['Più comuni', 'Cibo e bevande', 'Trasporti', 'Shopping', 'Intrattenimento', 'Salute e benessere', 'Casa e utenze', 'Lavoro e finanza', 'Viaggi'],
    ),
    (
      'en',
      AppLocalizationsEn(),
      ['Common', 'Food & Drink', 'Transport', 'Shopping', 'Entertainment', 'Health & Personal', 'Home & Utilities', 'Work & Finance', 'Travel'],
    ),
  ]) {
    test('[$tag] every icon group has its name', () {
      expect([for (final group in categoryIconGroups) group.label(l10n)], names);
    });

    // Read from the file itself: a key left out of one ARB is no compile error.
    test('[$tag] every icon group has a string in app_$tag.arb', () {
      final strings = jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync()) as Map;
      for (final group in categoryIconGroups) {
        final key = 'setIconGroup${group.id.name[0].toUpperCase()}${group.id.name.substring(1)}';
        expect(strings[key], isA<String>().having((s) => s.trim(), 'text', isNotEmpty), reason: key);
      }
    });
  }
}
