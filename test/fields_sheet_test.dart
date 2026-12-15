import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/fields_sheet.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';

/// A small sheet of typed fields (KitStati, *Cambiare server*): Cancel and the
/// amber answer, and the one "Scartare le modifiche?" before typing is dropped.
void main() {
  final it = AppLocalizationsIt();

  /// [answer] receives what the sheet gave back (null when it was let go).
  Future<void> open(
    WidgetTester tester,
    void Function(List<String>?) answer,
  ) async {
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
              onPressed: () async => answer(
                await showFieldsSheet(
                  context,
                  title: 'Server',
                  confirmLabel: 'Salva',
                  fields: const [
                    SheetField(label: 'Host', initial: '192.168.1.10'),
                  ],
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

  testWidgets('Cancel with nothing typed closes at once', (tester) async {
    List<String>? got = const ['unset'];
    await open(tester, (a) => got = a);
    await tester.tap(find.byKey(FieldsSheetKeys.cancel));
    await tester.pumpAndSettle();

    expect(find.byKey(FieldsSheetKeys.done), findsNothing);
    expect(find.text(it.commonDiscardTitle), findsNothing);
    expect(got, isNull);
  });

  testWidgets('Cancel after typing asks; Continue keeps what was typed', (
    tester,
  ) async {
    await open(tester, (_) {});
    await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), 'nas.local');
    await tester.pump();
    await tester.tap(find.byKey(FieldsSheetKeys.cancel));
    await tester.pumpAndSettle();

    expect(find.text(it.commonDiscardTitle), findsOneWidget);
    await tester.tap(find.text(it.commonKeepEditing));
    await tester.pumpAndSettle();
    expect(find.text('nas.local'), findsOneWidget);
  });

  testWidgets('Cancel after typing, then Discard: nothing comes back', (
    tester,
  ) async {
    List<String>? got = const ['unset'];
    await open(tester, (a) => got = a);
    await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), 'nas.local');
    await tester.pump();
    await tester.tap(find.byKey(FieldsSheetKeys.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(it.commonDiscard));
    await tester.pumpAndSettle();

    expect(find.byKey(FieldsSheetKeys.done), findsNothing);
    expect(got, isNull);
  });

  testWidgets('the amber key answers what was typed, trimmed', (tester) async {
    List<String>? got;
    await open(tester, (a) => got = a);
    await tester.enterText(find.byKey(FieldsSheetKeys.field(0)), ' nas.local ');
    await tester.pump();
    await tester.tap(find.byKey(FieldsSheetKeys.done));
    await tester.pumpAndSettle();

    expect(got, ['nas.local']);
  });
}
