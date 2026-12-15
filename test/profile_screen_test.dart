import 'dart:async';

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/profile/profile_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fixtures/load_geist.dart';

class _Auth extends Fake implements AuthService {
  _Auth({this.gate});

  /// Holds the sign-out until the test lets it go.
  final Completer<void>? gate;
  var signedOut = 0;

  @override
  Future<void> logout() async {
    signedOut++;
    await gate?.future;
  }
}

/// *Profilo* (KitImpostazioni.png): the picture or the letter, the name and the
/// e-mail on a display, and Esci at the foot, in the dark.
void main() {
  setUpAll(loadGeist);

  final en = AppLocalizationsEn();

  late _Auth auth;
  late GoRouter router;

  Future<void> pump(
    WidgetTester tester, {
    Map<String, dynamic>? profile = const {
      'username': 'Marta',
      'email': 'marta@example.test',
    },
    Locale locale = const Locale('en'),
    Completer<void>? gate,
    Size size = const Size(1080, 2400),
  }) async {
    auth = _Auth(gate: gate);
    router = GoRouter(
      initialLocation: '/settings/profile',
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const Text('login')),
        GoRoute(path: '/settings', builder: (_, _) => const Text('settings')),
        GoRoute(
          path: '/settings/profile',
          builder: (_, _) => const ProfileScreen(),
        ),
      ],
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          userProfileProvider.overrideWith((ref) async => profile),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the name, the e-mail and the letter on the disc', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Marta'), findsOneWidget);
    expect(find.text('marta@example.test'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text(en.setProfileAccount), findsOneWidget);
  });

  testWidgets('the display is calm: its lamp is off', (tester) async {
    await pump(tester);

    expect(tester.widget<Lamp>(find.byType(Lamp)).on, isFalse);
  });

  testWidgets('with no name stored the user is "User", with no e-mail line', (
    tester,
  ) async {
    await pump(tester, profile: {'username': '', 'email': ''});

    expect(find.text(en.authUser), findsOneWidget);
    expect(find.text('marta@example.test'), findsNothing);
  });

  testWidgets('the picture can be changed: a camera mark on the disc', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.byKey(ProfileKeys.avatar), findsOneWidget);
  });

  testWidgets('the screen has a back key', (tester) async {
    await pump(tester);

    expect(find.byType(RoundKey), findsOneWidget);
  });

  testWidgets('the picture control says what it does, not the screen name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(find.bySemanticsLabel(en.setChangePicture), findsOneWidget);
    handle.dispose();
  });

  testWidgets('on a short window it scrolls, and Esci can still be reached', (
    tester,
  ) async {
    // landscape: about 360 dp high, the content needs more than that
    await pump(tester, size: const Size(2250, 1012));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text(en.authSignOut));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.authSignOut));
    await tester.pumpAndSettle();

    expect(auth.signedOut, 1);
  });

  group('Esci', () {
    testWidgets('signs out and leaves for the login', (tester) async {
      await pump(tester);

      await tester.tap(find.text(en.authSignOut));
      await tester.pumpAndSettle();

      expect(auth.signedOut, 1);
      expect(find.text('login'), findsOneWidget);
    });

    testWidgets('is the dark key, the only thing that can be done here', (
      tester,
    ) async {
      await pump(tester);

      final key = tester.widget<BarButton>(find.byType(BarButton));
      expect(key.tone, BarButtonTone.dark);
      expect(key.wide, isTrue);
      expect(find.byType(BarButton), findsOneWidget);
    });

    testWidgets('a second touch while it signs out does nothing', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pump(tester, gate: gate);

      await tester.tap(find.text(en.authSignOut));
      await tester.pump();
      await tester.tap(find.text(en.authSignOut), warnIfMissed: false);
      await tester.pump();

      expect(auth.signedOut, 1);
      gate.complete();
      await tester.pumpAndSettle();
    });
  });
}
