import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';

/// The one question every sheet and form asks before it drops what was typed
/// (KitStati, *Scartare le modifiche?*).
void main() {
  final it = AppLocalizationsIt();

  /// A page on top of a home; [dirty] is what the guard reads at pop time.
  Future<void> open(
    WidgetTester tester, {
    required bool Function() dirty,
  }) async {
    await loadGeist();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DiscardGuard(
                    isDirty: dirty,
                    child: const Scaffold(body: Text('the form')),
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
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('with nothing typed, leaving is at once', (tester) async {
    await open(tester, dirty: () => false);
    await back(tester);

    expect(find.text('the form'), findsNothing);
    expect(find.text(it.commonDiscardTitle), findsNothing);
  });

  testWidgets('with edits, it asks; Continue keeps the form', (tester) async {
    await open(tester, dirty: () => true);
    await back(tester);

    expect(find.text(it.commonDiscardTitle), findsOneWidget);
    expect(find.text(it.commonDiscardBody), findsOneWidget);

    await tester.tap(find.text(it.commonKeepEditing));
    await tester.pumpAndSettle();
    expect(find.text('the form'), findsOneWidget);
    expect(find.text(it.commonDiscardTitle), findsNothing);
  });

  testWidgets('with edits, Discard leaves', (tester) async {
    await open(tester, dirty: () => true);
    await back(tester);
    await tester.tap(find.text(it.commonDiscard));
    await tester.pumpAndSettle();

    expect(find.text('the form'), findsNothing);
  });
}
