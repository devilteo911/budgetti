import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/settings/integrations_screen.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/integrations_pump.dart';
import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart' show ensureSqlite;

/// The Banca tab's capture switches. The Revolut switch flipped ON the moment it
/// was tapped and stayed ON after "Later" while the notice said access was
/// missing: a switch shows whether capture is actually working, switched on AND
/// allowed. The lamp of the notice is lit only for a capture the owner wants
/// that the phone does not let read.
void main() {
  final l10n = AppLocalizationsEn();

  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  Finder switchOf(Key row) => find.descendant(
    of: find.byKey(row),
    matching: find.byType(InstrumentSwitch),
  );
  bool isOn(WidgetTester tester, Key row) =>
      tester.widget<InstrumentSwitch>(switchOf(row)).value;

  Finder lamp({required bool on}) => find.descendant(
    of: find.byKey(IntegrationKeys.notice),
    matching: find.byWidgetPredicate((w) => w is Lamp && w.on == on),
  );

  /// Banca, with the phone's access as given.
  Future<IntegrationsRig> banca(
    WidgetTester tester, {
    bool access = false,
    Map<String, Object> prefs = const {},
  }) => pumpIntegrations(tester, access: access, prefs: prefs, tab: 1);

  /// A word of the question on top (the notice behind it may say it too).
  Finder inTheSheet(String text) =>
      find.descendant(of: find.byType(ConfirmSheet), matching: find.text(text));

  Future<void> tap(WidgetTester tester, Key row) async {
    await tester.tap(find.byKey(row));
    await tester.pumpAndSettle();
  }

  Future<void> grant(WidgetTester tester, IntegrationsRig rig) async {
    rig.listener.access = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  group('the notice: what the lamp says', () {
    testWidgets('nothing switched on: calm, and it says capture is off', (
      tester,
    ) async {
      await banca(tester);

      expect(find.text(l10n.intCaptureOff), findsOneWidget);
      expect(lamp(on: true), findsNothing);
    });

    testWidgets('access granted with a capture on: no lamp, a quiet key', (
      tester,
    ) async {
      final rig = await banca(tester, access: true);
      await tap(tester, IntegrationKeys.revolut);

      expect(find.text(l10n.intAccessGranted), findsOneWidget);
      expect(lamp(on: true), findsNothing);
      // The way to the system page stays, to check or revoke the access.
      await tester.tap(find.text(l10n.setOpenSettings));
      await tester.pumpAndSettle();
      expect(rig.listener.opened, 1);
    });

    testWidgets('access granted but nothing switched on promises nothing', (
      tester,
    ) async {
      await banca(tester, access: true);

      expect(find.text(l10n.intCaptureOff), findsOneWidget);
      expect(find.text(l10n.intAccessGranted), findsNothing);
      expect(lamp(on: true), findsNothing);
    });

    testWidgets(
      'a capture wanted without access lights the lamp and names it',
      (tester) async {
        await banca(tester);
        await tap(tester, IntegrationKeys.revolut);
        await tester.tap(find.text(l10n.setLater));
        await tester.pumpAndSettle();

        expect(find.text(l10n.intAccessMissing), findsOneWidget);
        expect(find.text(l10n.intAccessMissingBody), findsOneWidget);
        expect(lamp(on: true), findsOneWidget);
      },
    );

    testWidgets('its key opens the system settings', (tester) async {
      final rig = await banca(tester);
      await tap(tester, IntegrationKeys.revolut);
      await tester.tap(find.text(l10n.setLater));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.setOpenSettings));
      await tester.pumpAndSettle();

      expect(rig.listener.opened, 1);
    });

    testWidgets('granting access puts the lamp out', (tester) async {
      final rig = await banca(tester);
      await tap(tester, IntegrationKeys.revolut);
      await tester.tap(find.text(l10n.setLater));
      await tester.pumpAndSettle();
      expect(lamp(on: true), findsOneWidget);

      await grant(tester, rig);

      expect(lamp(on: true), findsNothing);
      expect(find.text(l10n.intAccessGranted), findsOneWidget);
    });
  });

  group('the Revolut switch', () {
    testWidgets('without access it stays off and the notice says so', (
      tester,
    ) async {
      await banca(tester);

      await tap(tester, IntegrationKeys.revolut);
      expect(find.byType(ConfirmSheet), findsOneWidget);
      expect(find.text(l10n.setNotificationAccess), findsOneWidget);
      await tester.tap(find.text(l10n.setLater));
      await tester.pumpAndSettle();

      expect(isOn(tester, IntegrationKeys.revolut), isFalse);
      expect(find.text(l10n.intAccessMissing), findsOneWidget);
    });

    testWidgets('it turns on by itself once access is granted', (tester) async {
      final rig = await banca(tester);
      await tap(tester, IntegrationKeys.revolut);
      await tester.tap(inTheSheet(l10n.setOpenSettings));
      await tester.pumpAndSettle();
      expect(rig.listener.opened, 1);
      expect(isOn(tester, IntegrationKeys.revolut), isFalse);

      // The owner grants access on the system screen and comes back.
      await grant(tester, rig);

      expect(isOn(tester, IntegrationKeys.revolut), isTrue);
    });

    testWidgets('with access already granted it turns on at once, no sheet', (
      tester,
    ) async {
      await banca(tester, access: true);

      await tap(tester, IntegrationKeys.revolut);

      expect(isOn(tester, IntegrationKeys.revolut), isTrue);
      expect(find.byType(ConfirmSheet), findsNothing);
    });

    testWidgets(
      'tapping a switch that shows off but is waiting cancels the wait',
      (tester) async {
        await banca(tester);
        await tap(tester, IntegrationKeys.revolut);
        await tester.tap(find.text(l10n.setLater));
        await tester.pumpAndSettle();
        expect(find.text(l10n.intAccessMissing), findsOneWidget);

        await tap(tester, IntegrationKeys.revolut);

        expect(isOn(tester, IntegrationKeys.revolut), isFalse);
        expect(find.text(l10n.intAccessMissing), findsNothing);
        expect(find.byType(ConfirmSheet), findsNothing);
      },
    );

    testWidgets('switching a working capture off turns it off', (tester) async {
      await banca(tester, access: true);
      await tap(tester, IntegrationKeys.revolut);

      await tap(tester, IntegrationKeys.revolut);

      expect(isOn(tester, IntegrationKeys.revolut), isFalse);
    });
  });

  // PayPal is the second switch of the same tab: same listener, same access
  // grant, same logic, its own pref.
  group('the PayPal switch', () {
    testWidgets('sits below the Revolut one, with its own words', (
      tester,
    ) async {
      await banca(tester);

      expect(find.text(l10n.intPayPal), findsOneWidget);
      expect(find.text(l10n.intPayPalSub), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(l10n.intPayPal)).dy,
        greaterThan(tester.getTopLeft(find.text(l10n.intRevolut)).dy),
      );
      expect(isOn(tester, IntegrationKeys.paypal), isFalse);
    });

    testWidgets('with access granted it turns on alone, Revolut stays off', (
      tester,
    ) async {
      final rig = await banca(tester, access: true);

      await tap(tester, IntegrationKeys.paypal);

      expect(isOn(tester, IntegrationKeys.paypal), isTrue);
      expect(isOn(tester, IntegrationKeys.revolut), isFalse);
      expect(find.byType(ConfirmSheet), findsNothing);
      expect(rig.prefs.getBool('paypal_sync_enabled'), isTrue);
      expect(rig.prefs.getBool('revolut_sync_enabled'), isNot(isTrue));
    });

    testWidgets('without access it stays off and the notice says so', (
      tester,
    ) async {
      await banca(tester);

      await tap(tester, IntegrationKeys.paypal);
      expect(find.text(l10n.setNotificationAccess), findsOneWidget);
      await tester.tap(find.text(l10n.setLater));
      await tester.pumpAndSettle();

      expect(isOn(tester, IntegrationKeys.paypal), isFalse);
      expect(find.text(l10n.intAccessMissing), findsOneWidget);
    });

    testWidgets('it turns on by itself once access is granted', (tester) async {
      final rig = await banca(tester);
      await tap(tester, IntegrationKeys.paypal);
      await tester.tap(inTheSheet(l10n.setOpenSettings));
      await tester.pumpAndSettle();
      expect(rig.listener.opened, 1);
      expect(isOn(tester, IntegrationKeys.paypal), isFalse);

      await grant(tester, rig);

      expect(isOn(tester, IntegrationKeys.paypal), isTrue);
      expect(isOn(tester, IntegrationKeys.revolut), isFalse);
    });

    testWidgets('tapping it while it waits for access cancels the wait', (
      tester,
    ) async {
      final rig = await banca(tester);
      await tap(tester, IntegrationKeys.paypal);
      await tester.tap(find.text(l10n.setLater));
      await tester.pumpAndSettle();

      await tap(tester, IntegrationKeys.paypal);

      expect(isOn(tester, IntegrationKeys.paypal), isFalse);
      expect(find.text(l10n.intAccessMissing), findsNothing);
      expect(find.byType(ConfirmSheet), findsNothing);
      expect(rig.prefs.getBool('paypal_sync_enabled'), isFalse);
    });

    testWidgets('the read-now row shows while either switch is on', (
      tester,
    ) async {
      await banca(tester, access: true);
      final readNow = find.byKey(IntegrationKeys.readNotifications);
      expect(readNow, findsNothing);

      await tap(tester, IntegrationKeys.paypal); // PayPal alone
      expect(readNow, findsOneWidget);

      await tap(tester, IntegrationKeys.revolut); // both
      await tap(tester, IntegrationKeys.paypal); // Revolut alone
      expect(readNow, findsOneWidget);

      await tap(tester, IntegrationKeys.revolut); // none
      expect(readNow, findsNothing);
    });

    // "Read now" drains whichever source is on and does not name Revolut when
    // the one that is on is PayPal.
    for (final (name, row) in [
      ('PayPal', IntegrationKeys.paypal),
      ('Revolut', IntegrationKeys.revolut),
    ]) {
      testWidgets('reading $name alone with nothing new says so neutrally', (
        tester,
      ) async {
        final rig = await banca(tester, access: true);
        await tap(tester, row);

        await tap(tester, IntegrationKeys.readNotifications);

        expect(rig.bank.drains, 1);
        expect(find.text(l10n.setNoNewNotifications), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.textContaining('Revolut'),
          ),
          findsNothing,
        );
      });
    }
  });
}
