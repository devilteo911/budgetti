import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The bar at the bottom of the four main screens: Home, Movimenti, the amber add
/// key, Statistiche, Impostazioni. A strip across the screen, on the sheet colour,
/// with a lamp on Movimenti while drafts wait for review.
void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pumpBar(
    WidgetTester tester, {
    int review = 0,
    int current = 0,
    ValueChanged<int>? onBranch,
    VoidCallback? onAdd,
    Brightness brightness = Brightness.light,
    double inset = 0,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.view.viewPadding = FakeViewPadding(bottom: inset * 3);
    tester.view.padding = FakeViewPadding(bottom: inset * 3);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewPadding();
      tester.view.resetPadding();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: BottomBar(
                slots: buildNavSlots(
                  l10n,
                  reviewCount: review,
                  onAdd: onAdd ?? () {},
                ),
                currentBranchIndex: current,
                onBranchSelected: onBranch ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'five places, in the order of the board, each named for a screen reader',
    (tester) async {
      await pumpBar(tester);

      final names = ['Dashboard', 'Transactions', 'Add', 'Stats', 'Settings'];
      var lastX = -1.0;
      for (final name in names) {
        final x = tester.getCenter(find.bySemanticsLabel(name)).dx;
        expect(x, greaterThan(lastX), reason: name);
        lastX = x;
      }
    },
  );

  testWidgets(
    'a place opens its screen; the add key opens the add flow instead',
    (tester) async {
      final opened = <int>[];
      var added = 0;
      await pumpBar(tester, onBranch: opened.add, onAdd: () => added++);

      await tester.tap(find.bySemanticsLabel('Stats'));
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.tap(find.bySemanticsLabel('Add'));

      expect(opened, [2, 3]);
      expect(added, 1);
    },
  );

  testWidgets(
    'the screen you are on is the filled icon in ink; the others are thin and soft',
    (tester) async {
      await pumpBar(tester, current: 0);
      final t = StrumentoTokens.light;

      expect(tester.widget<Icon>(find.byIcon(Icons.home)).color, t.ink);
      expect(find.byIcon(Icons.home_outlined), findsNothing);
      expect(tester.widget<Icon>(find.byIcon(Icons.sort)).color, t.soft);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.wb_sunny_outlined)).color,
        t.soft,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Dashboard')),
        containsSemantics(isSelected: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Transactions')),
        isNot(containsSemantics(isSelected: true)),
      );

      await pumpBar(tester, current: 3);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.wb_sunny_outlined)).color,
        t.ink,
      );
      expect(find.byIcon(Icons.home), findsNothing);
    },
  );

  testWidgets('the add key is amber, in light and dark', (tester) async {
    Color? amber() =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byKey(RoundKey.faceKey),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;

    await pumpBar(tester);
    expect(amber(), StrumentoTokens.light.amber);

    await pumpBar(tester, brightness: Brightness.dark);
    await tester.pumpAndSettle();
    expect(amber(), StrumentoTokens.dark.amber);
  });

  testWidgets(
    'a lamp on Movimenti while drafts wait, none when the inbox is empty',
    (tester) async {
      await pumpBar(tester, review: 0);
      expect(find.byType(Lamp), findsNothing);

      await pumpBar(tester, review: 3);
      expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
      // …and the count is said in words, not drawn as a badge.
      expect(find.byType(Badge), findsNothing);
      expect(
        find.bySemanticsLabel('Transactions, 3 transactions to review'),
        findsOneWidget,
      );
    },
  );

  testWidgets('a strip across the screen on the sheet colour', (tester) async {
    await pumpBar(tester);

    final bar = tester.getRect(find.byType(BottomBar));
    expect(bar.width, 360);
    expect(bar.bottom, 800);
    final strip = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(BottomBar),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (strip.decoration as BoxDecoration).color,
      StrumentoTokens.light.sheet,
    );
  });

  testWidgets(
    'over a gesture bar the strip reaches the edge and the icons stay above it',
    (tester) async {
      await pumpBar(tester, inset: 24);

      final bar = tester.getRect(find.byType(BottomBar));
      expect(bar.bottom, 800);
      expect(
        tester.getBottomLeft(find.bySemanticsLabel('Dashboard')).dy,
        lessThanOrEqualTo(800 - 24),
      );
    },
  );
}
