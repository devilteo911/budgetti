import 'dart:ui' show SemanticsFlag;

import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

/// The row of the settings lists (Impostazioni, Preferenze, Conti,
/// Integrazioni): a title, a line under it, a picture before and a thing after,
/// and a hairline to the next.
void main() {
  testWidgets('says its title and the line under it', (tester) async {
    await tester.pumpWidget(
      host(const InstrumentRow(title: 'Aspetto', subtitle: 'Tema e lingua')),
    );

    expect(find.text('Aspetto'), findsOneWidget);
    expect(find.text('Tema e lingua'), findsOneWidget);
  });

  testWidgets('with no line under it, only the title', (tester) async {
    await tester.pumpWidget(host(const InstrumentRow(title: 'Esci')));

    expect(find.text('Esci'), findsOneWidget);
  });

  testWidgets('a touch asks for the row', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(InstrumentRow(title: 'Aspetto', onTap: () => taps++)),
    );

    await tester.tap(find.text('Aspetto'));

    expect(taps, 1);
  });

  testWidgets('the whole row is touched, not only its words', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(InstrumentRow(title: 'A', onTap: () => taps++)),
    );

    final row = tester.getRect(find.byType(InstrumentRow));
    await tester.tapAt(row.centerRight - const Offset(8, 0));

    expect(taps, 1);
  });

  testWidgets('a row you can touch is 48 tall at least', (tester) async {
    await tester.pumpWidget(host(InstrumentRow(title: 'Esci', onTap: () {})));

    expect(
      tester.getSize(find.byType(InstrumentRow)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('a screen reader hears one button: title and line', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        InstrumentRow(
          title: 'Aspetto',
          subtitle: 'Tema e lingua',
          leading: const Icon(Icons.contrast),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
      ),
    );

    final s = tester.getSemantics(find.byType(InstrumentRow));
    expect(s.label, contains('Aspetto'));
    expect(s.label, contains('Tema e lingua'));
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isButton), isTrue);
    handle.dispose();
  });

  testWidgets('a toggled row is one node that is on, named once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var on = true;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => InstrumentRow(
            title: 'Notifiche push',
            subtitle: 'Avvisi principali',
            toggled: on,
            // the groove is a picture: the row is what is touched
            trailing: InstrumentSwitch(value: on, onChanged: null),
            onTap: () => set(() => on = !on),
          ),
        ),
      ),
    );

    final s = tester
        .getSemantics(find.byType(InstrumentRow))
        .getSemanticsData();
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.hasToggledState), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isToggled), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isEnabled), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isButton), isFalse, reason: 'a switch');
    expect('Notifiche push'.allMatches(s.label).length, 1);

    await tester.tap(find.text('Notifiche push'));
    await tester.pump();
    expect(on, isFalse, reason: 'touching the words turns it');
    await tester.tap(find.byType(InstrumentSwitch));
    await tester.pump();
    expect(on, isTrue, reason: 'and so does touching the groove');
    handle.dispose();
  });

  testWidgets('a toggled row with no tap is disabled, and says what it is', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const InstrumentRow(
          title: 'Scadenze partita IVA',
          subtitle: 'Nessun profilo',
          toggled: false,
          trailing: InstrumentSwitch(value: false, onChanged: null),
        ),
      ),
    );

    final s = tester
        .getSemantics(find.byType(InstrumentRow))
        .getSemanticsData();
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.hasToggledState), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isToggled), isFalse);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
    // ignore: deprecated_member_use
    expect(s.hasFlag(SemanticsFlag.isEnabled), isFalse);
    expect(s.label, contains('Nessun profilo'));
    handle.dispose();
  });

  testWidgets('a disabled switch row is faded, an enabled one is not', (
    tester,
  ) async {
    double opacityOf(WidgetTester tester) => tester
        .widgetList<Opacity>(
          find.descendant(
            of: find.byType(InstrumentRow),
            matching: find.byType(Opacity),
          ),
        )
        .map((o) => o.opacity)
        .reduce((a, b) => a < b ? a : b);

    await tester.pumpWidget(
      host(InstrumentRow(title: 'A', toggled: true, onTap: () {})),
    );
    expect(opacityOf(tester), 1);

    await tester.pumpWidget(
      host(const InstrumentRow(title: 'A', toggled: false)),
    );
    expect(opacityOf(tester), lessThan(1));
  });

  testWidgets('a taller row takes more room above and below its words', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const InstrumentRow(title: 'A', subtitle: 'b', hairline: false)),
    );
    final normal = tester.getSize(find.byType(InstrumentRow)).height;

    await tester.pumpWidget(
      host(
        const InstrumentRow(
          title: 'A',
          subtitle: 'b',
          hairline: false,
          vertical: 11,
        ),
      ),
    );

    expect(tester.getSize(find.byType(InstrumentRow)).height - normal, 6);
  });

  testWidgets('the hairline is there unless the row is the last', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const InstrumentRow(title: 'A', hairline: true)),
    );
    final withLine = tester.getSize(find.byType(InstrumentRow)).height;

    await tester.pumpWidget(
      host(const InstrumentRow(title: 'A', hairline: false)),
    );
    final without = tester.getSize(find.byType(InstrumentRow)).height;

    expect(withLine - without, 1);
  });
}
