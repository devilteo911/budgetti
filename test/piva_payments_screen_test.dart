import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/piva/piva_deadline_screen.dart';
import 'package:budgetti/features/piva/piva_payments_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_pump.dart' show PivaFinance;

final _now = DateTime(2026, 6, 20, 12);

/// The June minimi of Inarcassa (piva_test.dart): 464,17 + 141,67 + 45,50 = 651,34.
const _profile = PivaProfileData(
  atecoCode: '71.12.20',
  coefficient: 78,
  startYear: 2024,
  startupRate: true,
  fundType: 'inarcassa',
  fundName: '',
  subjectiveRate: 0,
  integrativeRate: 0,
  minSubjective: 0,
  minIntegrative: 0,
  inpsReduction: false,
  incomeCategories: ['Freelance'],
  fundYear: 2024,
  under35: true,
);

Transaction _out(
  String id,
  double amount, {
  String? to,
  String text = 'Inarcassa',
}) => Transaction(
  id: id,
  accountId: 'a',
  amount: -amount,
  date: DateTime(2026, 6, 15),
  description: text,
  category: 'Taxes',
  type: 'expense',
  taxCommitmentId: to,
);

/// *Pagamenti* and the deadline of several items: what the expenses linked to a
/// commitment say on the two screens, and what those screens write.
void main() {
  setUpAll(loadGeist);

  final en = AppLocalizationsEn();
  const june = '2026:minimi1';

  Future<PivaFinance> open(
    WidgetTester tester,
    Widget Function(PivaCommitment c) screen, {
    List<Transaction> txns = const [],
    List<PivaPaymentData> payments = const [],
    bool fail = false,
  }) async {
    final finance = PivaFinance(fail: fail);
    final rows = commitments(deadlines(_profile, txns, payments, _now), txns);
    final c = rows.singleWhere((c) => c.key == june);
    tester.view
      ..physicalSize = const Size(384, 853) * 2.8125
      ..devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeServiceProvider.overrideWithValue(finance),
          pivaDeadlinesProvider.overrideWithValue(rows),
          installmentTransactionsProvider.overrideWith(
            (ref) => Stream.value(txns),
          ),
          currencyProvider.overrideWithValue(
            NumberFormat.simpleCurrency(name: 'EUR', locale: 'en_US'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => screen(c))),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return finance;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  group('the payments', () {
    Widget payments(PivaCommitment c) => PivaPaymentsScreen(commitment: c);

    testWidgets('none yet: the whole amount is left, and nothing to settle', (
      tester,
    ) async {
      await open(tester, payments);

      expect(find.text('651.34'), findsOneWidget);
      expect(find.text(en.pivaDlNoPayments), findsOneWidget);
      expect(find.byKey(PivaPaymentsKeys.settle), findsNothing);
    });

    testWidgets(
      'attaching one links it to the commitment; one that pays another is not offered',
      (tester) async {
        final finance = await open(
          tester,
          payments,
          txns: [
            _out('free', 652),
            _out('taken', 90, to: '2026:minimi2', text: 'September'),
          ],
        );

        await tap(tester, find.byKey(PivaPaymentsKeys.attach));
        expect(find.text('September'), findsNothing);
        await tap(tester, find.text('Inarcassa'));

        expect(finance.links, [('free', june)]);
      },
    );

    testWidgets('in part: what is left, and an unlink per payment', (
      tester,
    ) async {
      final finance = await open(
        tester,
        payments,
        txns: [_out('a', 400, to: june)],
      );

      expect(find.text('251.34'), findsOneWidget);
      expect(find.text(en.pivaDlPaidOf('€400.00', '€651.34')), findsOneWidget);

      await tap(tester, find.byKey(PivaPaymentsKeys.unlink('a')));
      expect(finance.links, [('a', null)]);
    });

    testWidgets(
      '"Consider it settled" asks, writes every item to what was paid, and closes',
      (tester) async {
        final finance = await open(
          tester,
          payments,
          txns: [_out('a', 600, to: june)],
        );

        await tap(tester, find.byKey(PivaPaymentsKeys.settle));
        expect(find.text(en.pivaDlSettleTitle('€600.00')), findsOneWidget);
        expect(finance.payments, isEmpty);
        await tap(tester, find.text(en.pivaDlSettleKey).last);

        expect(finance.payments.map((p) => p.key), [
          '2026:minimi1_soggettivo',
          '2026:minimi1_integrativo',
          '2026:minimi1_maternita',
        ]);
        expect(
          finance.payments.fold<double>(0, (a, p) => a + p.amount),
          closeTo(600, 0.001),
        );
        expect(
          finance.payments.every((p) => p.paidDate == null),
          isTrue,
          reason: 'the links say it is paid',
        );
        expect(find.byType(PivaPaymentsScreen), findsNothing);
      },
    );

    testWidgets(
      'covered, with something over: paid, the surplus said, nothing to settle',
      (tester) async {
        await open(tester, payments, txns: [_out('a', 652, to: june)]);

        expect(find.text(en.pivaDlSurplus('€0.66')), findsOneWidget);
        expect(find.byKey(PivaPaymentsKeys.settle), findsNothing);
      },
    );

    testWidgets('a failing write says so in a toast, never the exception', (
      tester,
    ) async {
      await open(
        tester,
        payments,
        txns: [_out('a', 400, to: june)],
        fail: true,
      );

      await tap(tester, find.byKey(PivaPaymentsKeys.unlink('a')));

      expect(find.text(en.pivaDlSaveError(en.errUnexpected)), findsOneWidget);
      expect(find.textContaining('disk full'), findsNothing);
    });
  });

  group('a deadline of several items', () {
    Widget deadline(PivaCommitment c) =>
        PivaDeadlineScreen(deadline: c, now: _now);

    Future<void> save(WidgetTester tester) =>
        tap(tester, find.byKey(Keypad.keyOf('save')));

    testWidgets(
      'the keypad types the item picked, and only that one is written',
      (tester) async {
        final finance = await open(tester, deadline);
        expect(find.text('464.17'), findsOneWidget);

        await tap(tester, find.byKey(PivaDeadlineKeys.item));
        await tap(tester, find.text('Maternità 2026'));
        expect(find.text('45.50'), findsOneWidget);
        for (var i = 0; i < 5; i++) {
          await tap(tester, find.byKey(Keypad.keyOf('back')));
        }
        await tap(tester, find.byKey(Keypad.keyOf('5')));
        await tap(tester, find.byKey(Keypad.keyOf('0')));
        await save(tester);

        final s = finance.payments.single;
        expect(
          (s.key, s.amount, s.id, s.paidDate),
          ('2026:minimi1_maternita', 50, null, null),
        );
      },
    );

    testWidgets('"Paid" by hand marks every item', (tester) async {
      final finance = await open(tester, deadline);
      await tap(tester, find.byKey(PivaDeadlineKeys.paid));
      await save(tester);

      expect(finance.payments.map((p) => p.amount), [464.17, 141.67, 45.5]);
      expect(
        finance.payments.every((p) => DateUtils.isSameDay(p.paidDate, _now)),
        isTrue,
      );
    });

    testWidgets(
      'in part: the tiles say what was paid and ask for the next payment day',
      (tester) async {
        await open(tester, deadline, txns: [_out('a', 400, to: june)]);

        expect(
          find.text(en.pivaDlPaidOf('€400.00', '€651.34')),
          findsOneWidget,
        );
        expect(find.text(en.pivaDlNextPayment), findsOneWidget);
      },
    );

    testWidgets(
      'settled by its payments: "Paid" has no switch, and a save writes no paid day',
      (tester) async {
        final finance = await open(
          tester,
          deadline,
          txns: [_out('a', 652, to: june)],
        );

        expect(
          find.descendant(
            of: find.byKey(PivaDeadlineKeys.paid),
            matching: find.byType(InstrumentSwitch),
          ),
          findsNothing,
        );
        await save(tester);
        expect(finance.payments, hasLength(3));
        expect(finance.payments.every((p) => p.paidDate == null), isTrue);
      },
    );
  });
}
