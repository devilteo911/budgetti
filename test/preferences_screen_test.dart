import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:budgetti/core/services/notification_service.dart';
import 'package:budgetti/core/services/persistence_service.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/features/settings/preferences_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/load_geist.dart';

/// The reschedule a switch asks for: nothing reaches the plugin in a test.
class _Logic extends Fake implements NotificationLogic {
  @override
  Future<void> updateDailyReminder() async {}
}

/// What the phone says about the permission, and what was asked of it.
class _Service extends NotificationService {
  _Service({this.granted = true});

  bool granted;
  var openedSettings = 0;
  var requests = 0;

  @override
  Future<bool> isPermissionGranted() async => granted;

  @override
  Future<bool> requestPermissions() async {
    requests++;
    return granted;
  }

  @override
  Future<void> openSystemSettings() async => openedSettings++;
}

/// *Preferenze* (KitImpostazioni.png): the notifications' card, whose lamp is lit
/// only while the phone blocks what the owner asked for, the currency, and the
/// switches. The Partita IVA reminders row has its own suite
/// (`piva_reminders_switch_test.dart`).
void main() {
  setUpAll(loadGeist);

  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  Future<({_Service service, SharedPreferences prefs})> pump(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    bool granted = true,
    Locale locale = const Locale('en'),
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    final service = _Service(granted: granted);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          persistenceServiceProvider.overrideWithValue(PersistenceService(sp)),
          notificationServiceProvider.overrideWithValue(service),
          notificationLogicProvider.overrideWithValue(_Logic()),
          userProfileProvider.overrideWith(
            (ref) async => <String, dynamic>{'currency': 'EUR'},
          ),
          pivaProfileProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PreferencesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (service: service, prefs: sp);
  }

  bool lit(WidgetTester tester) => tester.widget<Lamp>(find.byType(Lamp)).on;

  group('the notifications card', () {
    testWidgets('blocked: the lamp is lit and a key leads to the settings', (
      tester,
    ) async {
      final t = await pump(tester, granted: false);

      expect(find.text(en.setNotifications), findsAtLeastNWidgets(1));
      expect(find.text(en.setNotifBlockedTitle), findsOneWidget);
      expect(find.text(en.setNotifBlockedBody), findsOneWidget);
      expect(lit(tester), isTrue);

      await tester.tap(find.widgetWithText(BarButton, en.setFixPermissions));
      await tester.pumpAndSettle();

      expect(t.service.openedSettings, 1);
    });

    testWidgets('granted: no lamp, no key, it only says they are on', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text(en.setNotifOnTitle), findsOneWidget);
      expect(find.text(en.setNotifOnBody), findsOneWidget);
      expect(lit(tester), isFalse);
      expect(find.byType(BarButton), findsNothing);
    });

    testWidgets('the owner turned them off: nothing is wrong, no lamp', (
      tester,
    ) async {
      // the permission is missing too, but they were not asked for
      await pump(
        tester,
        prefs: {'notifications_enabled': false},
        granted: false,
      );

      expect(find.text(en.setNotifOffTitle), findsOneWidget);
      expect(lit(tester), isFalse);
      expect(find.byType(BarButton), findsNothing);
    });

    testWidgets('back from the system settings with the permission given', (
      tester,
    ) async {
      final t = await pump(tester, granted: false);
      expect(lit(tester), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      t.service.granted = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(lit(tester), isFalse);
      expect(find.text(en.setNotifOnTitle), findsOneWidget);
      expect(find.byType(BarButton), findsNothing);
    });

    testWidgets('back from the system settings with it still refused', (
      tester,
    ) async {
      final t = await pump(tester, granted: false);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(lit(tester), isTrue);
      expect(t.service.openedSettings, 0);
    });

    testWidgets('the owner turns them off while the phone blocks: calm again', (
      tester,
    ) async {
      final t = await pump(tester, granted: false);
      expect(lit(tester), isTrue);

      await tester.tap(find.text(en.setPushNotifications));
      await tester.pumpAndSettle();

      expect(t.prefs.getBool('notifications_enabled'), isFalse);
      expect(lit(tester), isFalse, reason: 'they are no longer wanted');
      expect(find.text(en.setNotifOffTitle), findsOneWidget);
      expect(find.byType(BarButton), findsNothing);
    });

    testWidgets('in Italian, as the board says it', (tester) async {
      await pump(tester, granted: false, locale: const Locale('it'));

      expect(find.text('Il telefono le blocca'), findsOneWidget);
      expect(
        find.text('Nessun avviso arriva finché non dai il permesso.'),
        findsOneWidget,
      );
      expect(find.text('Correggi permessi'), findsOneWidget);
      expect(it.setPreferences, 'Preferenze');
    });
  });

  group('the currency', () {
    testWidgets('is a tile with the name and the code', (tester) async {
      await pump(tester);

      expect(find.text(en.setCurrency), findsOneWidget);
      expect(find.text('${en.setCurrencyEur} (EUR)'), findsOneWidget);
    });

    testWidgets('touching it offers the four, and choosing one keeps it', (
      tester,
    ) async {
      final t = await pump(tester);

      await tester.tap(find.text('${en.setCurrencyEur} (EUR)'));
      await tester.pumpAndSettle();

      for (final id in ['EUR', 'USD', 'GBP', 'JPY']) {
        expect(find.byKey(choiceRowKey(id)), findsOneWidget, reason: id);
      }

      await tester.tap(find.byKey(choiceRowKey('USD')));
      await tester.pumpAndSettle();

      expect(PersistenceService(t.prefs).getCurrency(), 'USD');
      expect(find.byKey(choiceRowKey('USD')), findsNothing, reason: 'closed');
    });
  });

  group('the switches', () {
    testWidgets('are the three of the board, each with its line', (
      tester,
    ) async {
      await pump(tester);

      for (final text in [
        en.setPushNotifications,
        en.setPushNotificationsSubtitle,
        en.setBudgetAlerts,
        en.setBudgetAlertsSubtitle,
        en.setDailyReminder,
        en.setDailyReminderSubtitle,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('the time of the reminder is there only while it is on', (
      tester,
    ) async {
      await pump(tester, prefs: {'daily_reminder_enabled': false});
      expect(find.text(en.setReminderTime), findsNothing);
    });

    testWidgets('and then says its time at the right', (tester) async {
      await pump(
        tester,
        prefs: {'daily_reminder_enabled': true, 'daily_reminder_time': '20:00'},
      );

      expect(find.text(en.setReminderTime), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
    });
  });

  group('the feel of the dials and sliders', () {
    Finder rowOf(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(InstrumentRow),
    );

    setUp(Feel.reset);
    tearDown(Feel.reset);

    testWidgets('two switches, vibration and sounds, both on at first', (
      tester,
    ) async {
      await pump(tester);

      for (final text in [
        en.setHaptics,
        en.setHapticsSubtitle,
        en.setSounds,
        en.setSoundsSubtitle,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(Feel.haptics, isTrue);
      expect(Feel.sounds, isTrue);
    });

    testWidgets('turning one off is kept, and told to Feel at once', (
      tester,
    ) async {
      final t = await pump(tester);

      await tester.ensureVisible(find.text(en.setSounds));
      await tester.tap(rowOf(en.setSounds));
      await tester.pumpAndSettle();

      expect(Feel.sounds, isFalse);
      expect(Feel.haptics, isTrue, reason: 'the other is not touched');
      expect(t.prefs.getBool('feel_sounds'), isFalse);

      await tester.tap(rowOf(en.setHaptics));
      await tester.pumpAndSettle();
      expect(Feel.haptics, isFalse);
      expect(t.prefs.getBool('feel_haptics'), isFalse);

      await tester.tap(rowOf(en.setSounds));
      await tester.pumpAndSettle();
      expect(Feel.sounds, isTrue);
    });

    testWidgets('a phone that turned them off starts quiet', (tester) async {
      await pump(tester, prefs: {'feel_haptics': false, 'feel_sounds': false});

      // the provider is what sets Feel at start: reading it is enough
      expect(Feel.haptics, isFalse);
      expect(Feel.sounds, isFalse);
    });
  });
}
