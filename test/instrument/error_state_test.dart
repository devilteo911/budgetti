import 'dart:io';

import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketbase/pocketbase.dart' show ClientException;

import '../fixtures/load_geist.dart';

/// The *Errore* board (KitStati): what happened, what is safe, the way to try
/// again. A silent server is its own state; any other fault is said in words.
void _noop() {}

void main() {
  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  Future<void> pumpError(
    WidgetTester tester,
    Object error, {
    Locale locale = const Locale('en'),
    VoidCallback? onRetry,
  }) async {
    await loadGeist();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ErrorState(error: error, onRetry: onRetry ?? () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('a server that does not answer: the lamp, what is safe, Retry', (
    tester,
  ) async {
    var retried = 0;
    await pumpError(
      tester,
      const SocketException('no route'),
      onRetry: () => retried++,
    );

    expect(find.text(en.errServerUnreachable), findsOneWidget);
    expect(find.text(en.errServerUnreachableBody), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
    expect(find.text(en.errChangeServer), findsOneWidget);

    await tester.tap(find.text(en.commonRetry));
    expect(retried, 1);
  });

  testWidgets('compact: the card alone, fit for a scrolling sheet', (
    tester,
  ) async {
    await loadGeist();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            // unbounded height: a Spacer or an Expanded in it would throw
            body: SingleChildScrollView(
              child: ErrorState(
                error: SocketException('no route'),
                onRetry: _noop,
                compact: true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(en.errServerUnreachable), findsOneWidget);
    // no foot to stand at in a sheet: no Change server key either
    expect(find.text(en.errChangeServer), findsNothing);
  });

  testWidgets('any other fault is said in words, never as the raw error', (
    tester,
  ) async {
    await pumpError(
      tester,
      ClientException(statusCode: 500, response: {'message': 'SELECT boom'}),
      locale: const Locale('it'),
    );

    expect(find.text(it.errSomething), findsOneWidget);
    expect(find.textContaining(it.errServer(500)), findsOneWidget);
    expect(find.textContaining(it.errSafe), findsOneWidget);
    expect(find.textContaining('SELECT boom'), findsNothing);
    // nothing to change the server for: it answered
    expect(find.text(it.errChangeServer), findsNothing);
  });

  testWidgets('an unexpected fault: what is safe, and nothing said twice', (
    tester,
  ) async {
    await pumpError(tester, StateError('disk'));

    expect(find.text(en.errSomething), findsOneWidget);
    expect(find.text(en.errSafe), findsOneWidget);
    expect(find.textContaining(en.errUnexpected), findsNothing);
  });
}
