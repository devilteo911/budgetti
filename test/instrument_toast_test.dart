import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The toast of the boards offers one key: Undo, or the [action] a screen names
/// (the review inbox after a statement import), and none when it offers neither.
void main() {
  Future<void> show(
    WidgetTester tester, {
    VoidCallback? undo,
    ({String label, VoidCallback onPressed})? action,
    Brightness brightness = Brightness.light,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(brightness: brightness),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                instrumentToast(context, 'Done', undo: undo, action: action),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a named action is the key, and it runs', (tester) async {
    var ran = 0;
    await show(tester, action: (label: 'Review', onPressed: () => ran++));

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    await tester.tap(find.text('Review'));
    expect(ran, 1);
  });

  testWidgets('undo alone keeps its word', (tester) async {
    var undone = 0;
    await show(tester, undo: () => undone++);

    await tester.tap(find.text('Undo'));
    expect(undone, 1);
  });

  testWidgets('with neither there is no key', (tester) async {
    await show(tester);

    expect(find.text('Done'), findsOneWidget);
    expect(find.byType(SnackBarAction), findsNothing);
  });

  // The boards' toast is a dark pill on the light phone and a dark grey one on
  // the dark phone, the action amber on both: never the light ink of a chip.
  for (final b in Brightness.values) {
    testWidgets('the pill is dark and the key amber in $b', (tester) async {
      await show(tester, brightness: b, undo: () {});

      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      final t = StrumentoTokens.of(tester.element(find.byType(SnackBar)));
      expect(bar.backgroundColor, t.keyFace);
      expect(
        tester.widget<SnackBarAction>(find.byType(SnackBarAction)).textColor,
        t.amber,
      );
    });
  }
}
