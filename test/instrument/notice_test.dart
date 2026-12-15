import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

/// The card that says what is wrong (Preferenze: "Il telefono le blocca",
/// Integrazioni: "Manca l'accesso", Partita IVA: "Manca un dato"): a label with
/// the lamp, the thing in bold, why, and the way out.
void main() {
  Lamp lamp(WidgetTester tester) => tester.widget<Lamp>(find.byType(Lamp));

  testWidgets('says the label, the title and the reason', (tester) async {
    await tester.pumpWidget(
      host(
        const InstrumentNotice(
          label: 'Notifiche',
          title: 'Il telefono le blocca',
          body: 'Nessun avviso arriva.',
        ),
      ),
    );

    expect(find.text('Notifiche'), findsOneWidget);
    expect(find.text('Il telefono le blocca'), findsOneWidget);
    expect(find.text('Nessun avviso arriva.'), findsOneWidget);
  });

  testWidgets('the lamp is lit only when asked', (tester) async {
    await tester.pumpWidget(
      host(
        const InstrumentNotice(label: 'L', title: 'T', body: 'B', lamp: true),
      ),
    );
    expect(lamp(tester).on, isTrue);

    await tester.pumpWidget(
      host(const InstrumentNotice(label: 'L', title: 'T', body: 'B')),
    );
    expect(lamp(tester).on, isFalse);
  });

  testWidgets('no way out given: no key at all', (tester) async {
    await tester.pumpWidget(
      host(const InstrumentNotice(label: 'L', title: 'T', body: 'B')),
    );

    expect(find.byType(BarButton), findsNothing);
  });

  testWidgets('the amber key answers, the quiet one under it too', (
    tester,
  ) async {
    var first = 0, second = 0;
    await tester.pumpWidget(
      host(
        InstrumentNotice(
          label: 'L',
          title: 'T',
          body: 'B',
          primary: 'Scrivi',
          onPrimary: () => first++,
          secondary: 'Usa il registro',
          onSecondary: () => second++,
        ),
      ),
    );

    await tester.tap(find.text('Scrivi'));
    await tester.tap(find.text('Usa il registro'));

    expect((first, second), (1, 1));
    expect(find.byType(BarButton), findsNWidgets(2));
  });

  testWidgets('a write on its way: neither key answers', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        InstrumentNotice(
          label: 'L',
          title: 'T',
          body: 'B',
          primary: 'Scrivi',
          onPrimary: () => taps++,
          secondary: 'Usa',
          onSecondary: () => taps++,
          busy: true,
        ),
      ),
    );

    await tester.tap(find.text('Scrivi'), warnIfMissed: false);
    await tester.tap(find.text('Usa'), warnIfMissed: false);

    expect(taps, 0);
  });

  testWidgets('the title is a heading of its own for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const InstrumentNotice(label: 'L', title: 'Titolo', body: 'B')),
    );

    expect(
      tester.getSemantics(find.text('Titolo')),
      containsSemantics(isHeader: true, label: 'Titolo'),
    );
    handle.dispose();
  });
}
