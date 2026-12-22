import 'dart:async' show Completer;

import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/features/piva/piva_deadlines_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_tab.dart'
    show pivaAllDeadlinesPath;
import 'package:budgetti/features/piva/piva_screen.dart';
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The day of the boards: Monday 14 December 2026, so the next deadline of the
/// board, Wednesday 16 December, is "fra 2 giorni".
final pivaToday = DateTime(2026, 12, 14, 12);

/// The Italian euro keeps a no-break space before the sign.
String nb(String s) => s.replaceAll(' €', ' €');

/// A made-up profile: an artigiani one by default (its fixed quarterly rates
/// are the calendar of a ledger with no income), Gestione Separata or a cassa
/// on request.
PivaProfileData pivaProfile({
  String fundType = 'artigiani',
  int startYear = 2020,
  double integrativeRate = 0,
  List<String> categories = const ['Freelance'],
  Map<String, double?> declaredIncome = const {},
  double coefficient = 67,
}) => PivaProfileData(
  atecoCode: '62.01',
  coefficient: coefficient,
  startYear: startYear,
  startupRate: false,
  fundType: fundType,
  fundName: '',
  subjectiveRate: fundType == 'cassa' ? 10 : 0,
  integrativeRate: integrativeRate,
  minSubjective: fundType == 'cassa' ? 100 : 0,
  minIntegrative: fundType == 'cassa' ? 50 : 0,
  inpsReduction: false,
  incomeCategories: categories,
  declaredIncome: declaredIncome,
);

Transaction pivaInvoice(
  double amount,
  DateTime date, {
  String id = 'invoice',
}) => Transaction(
  id: id,
  accountId: 'a',
  amount: amount,
  date: date,
  description: 'Invoice',
  category: 'Freelance',
  type: 'income',
);

/// A saved row. `due: null` is one with no day; `key` empty is a hand-made one.
PivaPaymentData pivaPayment(
  String id, {
  String key = '',
  String kind = 'contributi',
  String label = 'Rata',
  DateTime? due,
  double amount = 100,
  DateTime? paid,
  String note = '',
}) => PivaPaymentData(
  id: id,
  key: key,
  kind: kind,
  label: label,
  dueDate: due,
  amount: amount,
  paidDate: paid,
  note: note,
);

typedef SavedPayment = ({
  String? id,
  String key,
  String kind,
  String label,
  DateTime? dueDate,
  double amount,
  DateTime? paidDate,
  String note,
});

/// Records the writes the screens ask for and writes nothing: the one-tap payment
/// writes and the profile writes of the missing-year card. [fail] makes them
/// throw, as a full disk would; [gate] holds a profile write until it completes,
/// so a write can be in flight while the test acts.
class PivaFinance extends Fake implements FinanceService {
  PivaFinance({this.fail = false, this.gate});

  final bool fail;
  final Completer<void>? gate;
  final payments = <SavedPayment>[];
  final profiles = <PivaProfileInput>[];
  final links = <(String, String?)>[];

  @override
  Future<void> savePivaPayment({
    String? id,
    required String key,
    required String kind,
    required String label,
    required DateTime? dueDate,
    required double amount,
    DateTime? paidDate,
    String note = '',
  }) async {
    payments.add((
      id: id,
      key: key,
      kind: kind,
      label: label,
      dueDate: dueDate,
      amount: amount,
      paidDate: paidDate,
      note: note,
    ));
    if (fail) throw StateError('disk full');
  }

  @override
  Future<void> savePivaPayments(List<PivaPaymentData> rows) async {
    for (final r in rows) {
      await savePivaPayment(
        id: r.id.isEmpty ? null : r.id,
        key: r.key,
        kind: r.kind,
        label: r.label,
        dueDate: r.dueDate,
        amount: r.amount,
        paidDate: r.paidDate,
        note: r.note,
      );
    }
  }

  @override
  Future<void> linkTransactionToCommitment(
    String id,
    String? commitment,
  ) async {
    links.add((id, commitment));
    if (fail) throw StateError('disk full');
  }

  @override
  Future<void> savePivaProfile(PivaProfileInput input) async {
    profiles.add(input);
    await gate?.future;
    if (fail) throw StateError('disk full');
  }
}

class _FixedYear extends PivaYearNotifier {
  _FixedYear(this.year);

  final int year;

  @override
  int build() => year;
}

/// The view of a year by hand, the figures of the board: tests that draw what the
/// engine says do not need the engine (`piva_test.dart` and `piva_view_test.dart`
/// check that); they need to see the figures come out as the board says them.
PivaYearView boardView({
  int year = 2026,
  List<double>? months,
  List<double>? prior,
  double total = 50100,
  double priorTotal = 41065.57,
  double? pct = 22,
  int count = 12,
  bool carved = false,
  double gross = 50100,
  double toRemit = 0,
  bool declared = false,
  bool priorDeclared = false,
  bool noPrev = false,
  PivaYear? estimate,
}) {
  final m =
      months ??
      [3800, 4100, 4900, 4200, 4600, 5900, 4300, 2600, 4500, 4000, 4200, 3000];
  final best = m.reduce((a, b) => b > a ? b : a);
  return PivaYearView(
    year: year,
    months: m,
    priorMonths:
        prior ??
        [
          3000,
          3200,
          3600,
          3100,
          3700,
          4400,
          3300,
          2000,
          3700,
          3500,
          3600,
          2500,
        ],
    total: total,
    prior: priorTotal,
    pct: pct,
    concludedMonths: 11,
    average: declared ? null : 47100 / 11,
    count: count,
    best: best,
    bestMonth: m.indexOf(best),
    currentMonth: 11,
    hasData: true,
    carved: carved,
    gross: gross,
    toRemit: toRemit,
    estimate:
        estimate ??
        PivaYear(
          year: year,
          revenue: total,
          grossIncome: 33567,
          contributionsPaid: 14130.57,
          taxable: 19436.43,
          tax: 971.82,
          contributions: 8750.92,
          net: 40377.26,
        ),
    ratePct: 5,
    declared: declared,
    priorDeclared: priorDeclared,
    noPrev: noPrev,
  );
}

/// The Partita IVA screens over made-up provider values, the way the app opens
/// them: on a 384 × 853 dp phone, both routes under a GoRouter. [view] stands in
/// for [pivaViewProvider] (a hand-made year per year asked); without it the real
/// derivation runs over [profile] (an artigiani one unless given; [noProfile]
/// is none at all), [payments] and [txns]. [paymentStream] is one a test can add
/// to while the screen is up.
Future<void> pumpPiva(
  WidgetTester tester, {
  PivaProfileData? profile,
  bool noProfile = false,
  List<Transaction> txns = const [],
  List<PivaPaymentData> payments = const [],
  Stream<List<PivaPaymentData>>? paymentStream,
  Stream<DateTime?>? ledger,
  DateTime? ledgerStart,
  FinanceService? finance,
  PivaYearView Function(int year)? view,
  Locale locale = const Locale('it'),
  DateTime? now,
  int year = 2026,
  String initial = '/',
  bool settle = true,
  Size size = const Size(384, 853),
}) async {
  tester.view
    ..physicalSize = size * 2.8125
    ..devicePixelRatio = 2.8125;
  addTearDown(tester.view.reset);
  final italian = locale.languageCode == 'it';
  final today = now ?? pivaToday;
  final have = noProfile ? null : (profile ?? pivaProfile());
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => PivaScreen(now: today),
      ),
      GoRoute(
        path: pivaAllDeadlinesPath,
        builder: (_, _) => PivaDeadlinesScreen(now: today),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      // Riverpod retries a failed read, showing it as loading again meanwhile
      retry: (_, _) => null,
      overrides: [
        if (finance != null) financeServiceProvider.overrideWithValue(finance),
        pivaYearProvider.overrideWith(() => _FixedYear(year)),
        if (view != null)
          pivaViewProvider.overrideWith(
            (ref, y) => AsyncData<PivaYearView?>(have == null ? null : view(y)),
          ),
        pivaProfileProvider.overrideWith((ref) => Stream.value(have)),
        pivaPaymentsProvider.overrideWith(
          (ref) => paymentStream ?? Stream.value(payments),
        ),
        pivaTransactionsProvider.overrideWith((ref) => Stream.value(txns)),
        pivaLedgerStartProvider.overrideWith(
          (ref) =>
              ledger ??
              Stream.value(ledgerStart ?? DateTime(year - 2, 6, 1, 12)),
        ),
        // What the profile screen reads when it opens.
        categoriesProvider.overrideWith(
          (ref) => Stream.value(const <Category>[]),
        ),
        currencyProvider.overrideWithValue(
          NumberFormat.simpleCurrency(
            name: 'EUR',
            locale: italian ? 'it_IT' : 'en_US',
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  // The streams emit on the next frames, and the tabs are built only then.
  await tester.pump();
  await tester.pump();
  if (settle) await tester.pumpAndSettle();
}

/// The texts under [finder], in reading order.
List<String> textsIn(WidgetTester tester, Finder finder) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: finder, matching: find.byType(Text)),
  ))
    t.data ?? t.textSpan?.toPlainText() ?? '',
];
