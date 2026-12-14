import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/features/transactions/transaction_filter_sheet.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Opening the filter sheet and its date range picker with the range the
/// filter starts on. The picker's last selectable day is today, and it asserts
/// when the range it is handed ends later: with a default that ran to
/// 31 December, the chip did nothing for all but one day of the year.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();
    await tester.runAsync(GoogleFonts.pendingFonts);
  }

  for (final (tag, locale, l10n) in [
    ('it', const Locale('it'), AppLocalizationsIt()),
    ('en', const Locale('en'), AppLocalizationsEn()),
  ]) {
    testWidgets('[$tag] the date range picker opens on the default range', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(const <Category>[])),
          tagsProvider.overrideWith((ref) => Stream.value(const <Tag>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(palette: AppPalette.values.first, brightness: Brightness.dark),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: TransactionFilterSheet()),
        ),
      ));
      await settle(tester);

      // The custom chip reads the range's dates ("01 gen → 14 dic"), or its own
      // name on the two days of the year when the default is a "last N days" preset.
      await tester.tap(find.textContaining(RegExp('→|${l10n.txCustom}')));
      await settle(tester);

      expect(find.byType(DateRangePickerDialog), findsOneWidget);
    });
  }
}
