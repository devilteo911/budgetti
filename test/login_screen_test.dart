import 'dart:io';

import 'package:budgetti/features/auth/login_screen.dart';
import 'package:budgetti/features/auth/widgets/auth_parts.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketbase/pocketbase.dart' as pb;

import 'fixtures/auth_pump.dart';

/// The sign-in (`Accesso.png`): the fields in one sheet, the key lit only when
/// both are filled, and — only when the server does not answer — the server's
/// address where the failure was.
void main() {
  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  Future<AuthRig> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    String serverUrl = 'http://192.168.1.10:8090',
  }) async {
    final rig = await pumpAuth(
      tester,
      screen: const LoginScreen(),
      locale: locale,
      serverUrl: serverUrl,
    );
    await tester.pumpAndSettle();
    return rig;
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byKey(AuthKeys.email), ' me@home.it ');
    await tester.enterText(find.byKey(AuthKeys.password), 'secret');
    await tester.pump();
  }

  group('the sheet', () {
    testWidgets('the key is out until both fields hold something', (
      tester,
    ) async {
      final rig = await open(tester);
      expect(find.text(en.authSameCredentials), findsOneWidget);

      await tester.tap(find.byKey(AuthKeys.signIn), warnIfMissed: false);
      await tester.pump();
      expect(rig.login.attempts, isEmpty);

      await tester.enterText(find.byKey(AuthKeys.email), 'me@home.it');
      await tester.pump();
      await tester.tap(find.byKey(AuthKeys.signIn), warnIfMissed: false);
      expect(rig.login.attempts, isEmpty, reason: 'no password yet');

      await tester.enterText(find.byKey(AuthKeys.password), 'secret');
      await tester.pump();
      await tester.tap(find.byKey(AuthKeys.signIn));
      await tester.pumpAndSettle();
      expect(rig.login.attempts, [('me@home.it', 'secret')]);
    });

    testWidgets('Show turns the password into letters and back', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.byKey(AuthKeys.password), 'secret');
      TextField field() => tester.widget<TextField>(
        find.descendant(
          of: find.byKey(AuthKeys.password),
          matching: find.byType(TextField),
        ),
      );
      expect(field().obscureText, isTrue);

      await tester.tap(find.byKey(AuthKeys.show));
      await tester.pump();
      expect(field().obscureText, isFalse);
      expect(find.text(en.authHide), findsOneWidget);

      await tester.tap(find.byKey(AuthKeys.show));
      await tester.pump();
      expect(field().obscureText, isTrue);
    });

    testWidgets('the head names the server, in Italian too', (tester) async {
      await open(tester, locale: const Locale('it'));
      expect(find.text('192.168.1.10'), findsOneWidget);
      expect(find.text(it.authLogIn), findsWidgets);
    });

    testWidgets('a refused sign-in is said and the sheet stays', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.login.failWith = pb.ClientException(
        statusCode: 400,
        response: {'message': 'Failed to authenticate.'},
      );
      await fill(tester);
      await tester.tap(find.byKey(AuthKeys.signIn));
      await tester.pumpAndSettle();

      expect(find.text('Failed to authenticate.'), findsOneWidget);
      expect(find.byKey(AuthKeys.email), findsOneWidget);
      expect(find.byKey(AuthKeys.host), findsNothing);
    });
  });

  group('the server does not answer', () {
    Future<AuthRig> silent(WidgetTester tester) async {
      final rig = await open(tester);
      rig.login.failWith = pb.ClientException(
        originalError: const SocketException('no route'),
      );
      await fill(tester);
      await tester.tap(find.byKey(AuthKeys.signIn));
      await tester.pumpAndSettle();
      return rig;
    }

    testWidgets('the sheet becomes the address, the head says so', (
      tester,
    ) async {
      await silent(tester);

      expect(find.text("The server\nisn't answering"), findsOneWidget);
      expect(find.text(en.authServerSilent), findsOneWidget);
      expect(find.text('192.168.1.10:8090'), findsOneWidget);
      expect(find.byKey(AuthKeys.email), findsNothing);
      expect(find.byKey(AuthKeys.host), findsOneWidget);
      expect(find.text(en.authServerHint), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(AuthKeys.host),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '192.168.1.10',
      );
    });

    testWidgets('Back is the sign-in again, with what was typed', (
      tester,
    ) async {
      await silent(tester);
      await tester.tap(find.byKey(AuthKeys.back));
      await tester.pumpAndSettle();

      expect(find.byKey(AuthKeys.email), findsOneWidget);
      expect(find.text(' me@home.it '), findsOneWidget);
      expect(find.text(en.authServerSilent), findsNothing);
    });

    testWidgets('Try again stores the address and signs in once more', (
      tester,
    ) async {
      final rig = await silent(tester);
      rig.login.failWith = null;
      await tester.enterText(find.byKey(AuthKeys.host), '10.0.0.7');
      await tester.enterText(find.byKey(AuthKeys.port), '8091');
      await tester.pump();
      await tester.tap(find.byKey(AuthKeys.tryAgain));
      await tester.pumpAndSettle();

      expect(rig.prefs.getString('pb_server_url'), 'http://10.0.0.7:8091');
      expect(rig.pocketbase.baseURL, 'http://10.0.0.7:8091');
      expect(rig.login.attempts.last, ('me@home.it', 'secret'));
    });

    testWidgets('Try again, and the server refuses the password: the sign-in', (
      tester,
    ) async {
      final rig = await silent(tester);
      rig.login.failWith = pb.ClientException(
        statusCode: 400,
        response: {'message': 'Failed to authenticate.'},
      );
      await tester.tap(find.byKey(AuthKeys.tryAgain));
      await tester.pumpAndSettle();

      // it answered: not the silent screen any more, and it says what it said
      expect(find.byKey(AuthKeys.email), findsOneWidget);
      expect(find.text(en.authServerSilent), findsNothing);
      expect(find.text('Failed to authenticate.'), findsOneWidget);
    });

    testWidgets('a proxy that has no server behind it is a silent server', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.login.failWith = pb.ClientException(statusCode: 502);
      await fill(tester);
      await tester.tap(find.byKey(AuthKeys.signIn));
      await tester.pumpAndSettle();

      expect(find.byKey(AuthKeys.host), findsOneWidget);
    });

    testWidgets('Try again against a server that still is silent stays here', (
      tester,
    ) async {
      final rig = await silent(tester);
      await tester.tap(find.byKey(AuthKeys.tryAgain));
      await tester.pumpAndSettle();

      expect(rig.login.attempts.length, 2);
      expect(find.byKey(AuthKeys.host), findsOneWidget);
    });
  });

  testWidgets('nothing stored: the head offers to set the server', (
    tester,
  ) async {
    await open(tester, serverUrl: '');
    expect(find.text(en.authSetServer), findsOneWidget);
  });
}
