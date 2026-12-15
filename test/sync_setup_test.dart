import 'dart:async';

import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/auth/onboarding_screen.dart';
import 'package:budgetti/features/auth/sync_setup_screen.dart';
import 'package:budgetti/features/auth/widgets/auth_parts.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketbase/pocketbase.dart' as pb;

import 'fixtures/auth_pump.dart';

/// The first sync choice (`Accesso.png`, *Primo allineamento*) and its two
/// working states: the counts side by side, the right choice amber and the
/// senseless one out, then the run counted while the name is asked.
void main() {
  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  Future<AuthRig> open(
    WidgetTester tester, {
    Map<String, int>? server = const {'transactions': 1248, 'accounts': 3},
    int device = 0,
    String username = '',
    Locale locale = const Locale('en'),
  }) async {
    final rig = await pumpAuth(
      tester,
      screen: const SyncSetupScreen(),
      counts: server,
      deviceTransactions: device,
      username: username,
      locale: locale,
    );
    await settleAuth(tester);
    return rig;
  }

  Color? faceOf(WidgetTester tester, Key key) {
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(of: find.byKey(key), matching: find.byType(DecoratedBox))
          .first,
    );
    return (box.decoration as BoxDecoration).color;
  }

  double fadeOf(WidgetTester tester, Key key) => tester
      .widget<Opacity>(
        find
            .descendant(of: find.byKey(key), matching: find.byType(Opacity))
            .first,
      )
      .opacity;

  group('the choice', () {
    testWidgets('an empty phone and a full server: counts, advice, one off', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(en.authFirstAlignment), findsOneWidget);
      expect(find.text('1,248'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text(en.authCaptionPhoneEmpty), findsOneWidget);
      expect(find.text(en.authUseServerDataSubtitle(1248)), findsOneWidget);
      // the right choice is amber, the one with nothing to do is faded
      expect(
        faceOf(tester, AuthKeys.useServer),
        isNot(faceOf(tester, AuthKeys.later)),
      );
      expect(fadeOf(tester, AuthKeys.useServer), 1);
      expect(fadeOf(tester, AuthKeys.upload), lessThan(1));
      expect(find.text(en.authNothingToUpload), findsOneWidget);
    });

    testWidgets('a full phone and an empty server: upload is the amber one', (
      tester,
    ) async {
      final rig = await open(
        tester,
        server: const {'transactions': 0},
        device: 3,
      );

      expect(find.text(en.authCaptionServerEmpty), findsOneWidget);
      expect(find.text(en.authNothingToDownload), findsOneWidget);
      expect(fadeOf(tester, AuthKeys.useServer), lessThan(1));
      expect(fadeOf(tester, AuthKeys.upload), 1);
      // a faded tile does not answer
      await tester.tap(find.byKey(AuthKeys.useServer), warnIfMissed: false);
      await tester.pump();
      expect(rig.sync.runs, isEmpty);
    });

    testWidgets('both full: nothing is advised, both are offered', (
      tester,
    ) async {
      await open(tester, device: 5);

      expect(find.text(en.authCaptionBoth), findsOneWidget);
      expect(fadeOf(tester, AuthKeys.useServer), 1);
      expect(fadeOf(tester, AuthKeys.upload), 1);
      expect(
        faceOf(tester, AuthKeys.useServer),
        faceOf(tester, AuthKeys.upload),
      );
    });

    testWidgets('in Italian, with the Italian thousands', (tester) async {
      await open(tester, locale: const Locale('it'));

      expect(find.text('1.248'), findsOneWidget);
      expect(find.text(it.authCaptionPhoneEmpty), findsOneWidget);
      expect(find.text(it.authRestoreBackup), findsOneWidget);
      expect(find.text(it.authContinueWithoutSync), findsOneWidget);
    });

    testWidgets('a server that does not answer: the lamp, and Retry or Later', (
      tester,
    ) async {
      final rig = await open(tester, server: null);

      expect(find.text(en.authServerUnreachable), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
      expect(find.byKey(AuthKeys.useServer), findsNothing);

      rig.server.answer = const {'transactions': 7};
      await tester.tap(find.byKey(AuthKeys.retry));
      await settleAuth(tester);
      expect(find.byKey(AuthKeys.useServer), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('a refusal of the count is said as it is, not as silence', (
      tester,
    ) async {
      final rig = await open(tester, server: null); // silent first
      rig.server.failWith = pb.ClientException(statusCode: 403);
      await tester.tap(find.byKey(AuthKeys.retry));
      await settleAuth(tester);

      expect(find.text(en.authServerUnreachable), findsNothing);
      expect(find.byKey(AuthKeys.useServer), findsNothing);
    });

    testWidgets('Later goes on without a run, to the name if there is none', (
      tester,
    ) async {
      final rig = await open(tester);
      await tester.tap(find.byKey(AuthKeys.later));
      await tester.pumpAndSettle();

      expect(rig.sync.runs, isEmpty);
      expect(find.text('went to /onboarding'), findsOneWidget);
    });

    testWidgets('Later goes to the home when the name is known', (
      tester,
    ) async {
      await open(tester, username: 'Gio');
      await tester.tap(find.byKey(AuthKeys.later));
      await tester.pumpAndSettle();

      expect(find.text('went to /dashboard'), findsOneWidget);
    });
  });

  group('the download', () {
    testWidgets('is a full pull, counted on the display, with the name asked', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.sync.gate = Completer();
      rig.sync.script = (onFetched) {
        onFetched('categories', 12);
        onFetched('transactions', 812);
      };
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pump();
      await tester.pump();

      expect(rig.sync.runs, [(full: true, pull: true, push: false)]);
      expect(find.text(en.authDownloading), findsOneWidget);
      expect(find.text('812'), findsOneWidget);
      expect(find.text(en.authOfTotal('1,248')), findsOneWidget);
      expect(find.text(en.authDownloadMore), findsOneWidget);
      // the choice is gone, the name is asked
      expect(find.byKey(AuthKeys.useServer), findsNothing);
      expect(find.text(en.authNameWhileWaiting), findsOneWidget);
      expect(find.byKey(AuthKeys.name), findsOneWidget);

      rig.sync.gate!.complete();
      await tester.pumpAndSettle();
      // finished, but waiting for the key: the name is not known yet
      expect(find.text('went to /dashboard'), findsNothing);
      expect(find.text(en.authAllDone), findsOneWidget);
      expect(find.text('1,248'), findsOneWidget);
    });

    testWidgets('before the transactions the caption says what comes first', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.sync.gate = Completer();
      rig.sync.script = (onFetched) => onFetched('categories', 12);
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pump();
      await tester.pump();

      expect(find.text(en.authDownloadFirst), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      rig.sync.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('Start with a name too short is refused, nothing is stored', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.sync.gate = Completer();
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byKey(AuthKeys.name), 'Gi');
      await tester.tap(find.byKey(AuthKeys.start));
      await tester.pump();
      expect(find.text(en.authNameMinLength(3)), findsOneWidget);
      expect(rig.prefs.getString('profile_username'), isNull);

      // typing again takes the refusal off
      await tester.enterText(find.byKey(AuthKeys.name), 'Gio');
      await tester.pump();
      expect(find.text(en.authNameNote), findsOneWidget);

      rig.sync.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets(
      'Start while it runs keeps the name and opens the home at the end',
      (tester) async {
        final rig = await open(tester);
        rig.sync.gate = Completer();
        await tester.tap(find.byKey(AuthKeys.useServer));
        await tester.pump();
        await tester.pump();

        await tester.enterText(find.byKey(AuthKeys.name), ' Gio ');
        await tester.tap(find.byKey(AuthKeys.start));
        await tester.pump();
        expect(rig.prefs.getString('profile_username'), 'Gio');
        expect(find.text('went to /dashboard'), findsNothing);

        rig.sync.gate!.complete();
        await tester.pumpAndSettle();
        expect(find.text('went to /dashboard'), findsOneWidget);
      },
    );

    testWidgets('Start after it ended opens the home at once', (tester) async {
      final rig = await open(tester);
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pumpAndSettle();
      expect(find.text('went to /dashboard'), findsNothing);

      await tester.enterText(find.byKey(AuthKeys.name), 'Gio');
      await tester.tap(find.byKey(AuthKeys.start));
      await tester.pumpAndSettle();
      expect(rig.prefs.getString('profile_username'), 'Gio');
      expect(find.text('went to /dashboard'), findsOneWidget);
    });

    testWidgets('a name already known: no question, the home when it ends', (
      tester,
    ) async {
      final rig = await open(tester, username: 'Gio');
      rig.sync.gate = Completer();
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(AuthKeys.name), findsNothing);
      expect(find.byKey(AuthKeys.start), findsNothing);
      rig.sync.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('went to /dashboard'), findsOneWidget);
    });

    testWidgets('a failed run is said and the choice comes back', (
      tester,
    ) async {
      final rig = await open(tester);
      rig.sync.failWith = StateError('boom');
      await tester.tap(find.byKey(AuthKeys.useServer));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('${en.authActionDownload} failed'),
        findsOneWidget,
      );
      expect(find.byKey(AuthKeys.useServer), findsOneWidget);
      expect(find.text('went to /dashboard'), findsNothing);
    });
  });

  group('the upload', () {
    testWidgets('is a full push, on the same display', (tester) async {
      final rig = await open(
        tester,
        server: const {'transactions': 0},
        device: 4,
      );
      rig.sync.gate = Completer();
      await tester.tap(find.byKey(AuthKeys.upload));
      await tester.pump();
      await tester.pump();

      expect(rig.sync.runs, [(full: true, pull: false, push: true)]);
      expect(find.text(en.authUploading), findsOneWidget);
      expect(find.text(en.authUploadCaption), findsOneWidget);
      rig.sync.gate!.complete();
      await tester.pumpAndSettle();
    });
  });

  group('the name on its own', () {
    testWidgets('too short is refused; a name is kept and the home opens', (
      tester,
    ) async {
      final rig = await pumpAuth(tester, screen: const OnboardingScreen());
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(AuthKeys.name), 'Gi');
      await tester.tap(find.byKey(AuthKeys.start));
      await tester.pump();
      expect(find.text(en.authNameMinLength(3)), findsOneWidget);
      expect(rig.prefs.getString('profile_username'), isNull);

      await tester.enterText(find.byKey(AuthKeys.name), 'Gio');
      await tester.tap(find.byKey(AuthKeys.start));
      await tester.pumpAndSettle();
      expect(rig.prefs.getString('profile_username'), 'Gio');
      expect(find.text('went to /dashboard'), findsOneWidget);
    });
  });
}
