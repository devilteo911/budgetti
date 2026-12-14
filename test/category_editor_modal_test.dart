import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/features/settings/widgets/category_editor_modal.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// The category editor's Cancel button goes through the discard guard like every
/// other way of closing the sheet: a form with typed changes asks first, a clean
/// one closes at once. Opened the way the app does it, with `showAppSheet` from a
/// routed page, so the button's pop is go_router's.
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

  /// Waits for every font asked for so far, then for the frames that follow.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();
    await tester.runAsync(GoogleFonts.pendingFonts);
  }

  /// A page with one button, "open", that opens the editor on [category].
  Future<void> openEditor(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSheet(
                context,
                isScrollControlled: true,
                builder: (_) => CategoryEditorModal(category: category, onSave: (_) {}),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.buildTheme(palette: AppPalette.values.first, brightness: Brightness.dark),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  for (final (tag, locale, l10n) in [
    ('it', const Locale('it'), AppLocalizationsIt()),
    ('en', const Locale('en'), AppLocalizationsEn()),
  ]) {
    final editor = find.text(l10n.setEditCategory);
    final question = find.text(l10n.commonDiscardTitle);

    testWidgets('[$tag] cancel on a changed form asks before discarding it', (tester) async {
      await openEditor(tester, locale);
      expect(editor, findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Bills'), 'Billszz');
      await tester.pump();
      await tester.tap(find.text(l10n.commonCancel));
      await settle(tester);

      // The question is up and the editor, with what was typed, is still behind it.
      expect(question, findsOneWidget);
      expect(editor, findsOneWidget);

      // Discard: the editor closes.
      await tester.tap(find.text(l10n.commonDiscard));
      await settle(tester);
      expect(question, findsNothing);
      expect(editor, findsNothing);
    });

    // Every field counts as typed, not only the name (the one that redraws a preview).
    testWidgets('[$tag] cancel after typing only a description asks too', (tester) async {
      await openEditor(tester, locale);

      await tester.enterText(
          find.widgetWithText(TextField, l10n.setCategoryDescriptionHint), 'monthly bills');
      await tester.pump();
      await tester.tap(find.text(l10n.commonCancel));
      await settle(tester);

      expect(question, findsOneWidget);
      expect(editor, findsOneWidget);
    });

    testWidgets('[$tag] cancel on an untouched form closes it at once', (tester) async {
      await openEditor(tester, locale);
      expect(editor, findsOneWidget);

      await tester.tap(find.text(l10n.commonCancel));
      await settle(tester);

      expect(question, findsNothing);
      expect(editor, findsNothing);
    });
  }
}
