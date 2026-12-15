import 'dart:async';

import 'package:flutter/material.dart';
import 'package:budgetti/core/database/database.dart'
    hide Category, Tag, Account, Transaction, Budget, Installment;
import 'package:budgetti/core/database/database.dart' as db show Transaction;
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/services/fx_rates.dart' show euroEstimate;
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';

// The pure derivations and their result types live here; re-exported so the
// screens keep importing one file.
import 'package:budgetti/core/finance_math.dart';
export 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/models/tag.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/period.dart' show defaultFilterRange;
import 'package:budgetti/models/piva.dart' show PivaDeadline, PivaPaymentData, PivaProfileData, deadlines;
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:budgetti/core/services/persistence_service.dart';
import 'package:budgetti/core/theme/ledger_style.dart';

import 'package:budgetti/core/services/backup_service.dart';
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:budgetti/core/services/notification_service.dart';
import 'package:budgetti/core/services/google_auth_service.dart';
import 'package:budgetti/core/services/google_drive_service.dart';
import 'package:budgetti/core/services/sheets_sync_service.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/services/ocr_service.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:pocketbase/pocketbase.dart' as pb;
import 'package:budgetti/core/services/import_service.dart';
import 'package:budgetti/core/services/gmail_service.dart';
import 'package:budgetti/core/services/bank_sync_service.dart';
import 'package:budgetti/core/services/notification_listener_service.dart';
import 'package:budgetti/core/services/color_slots.dart';
import 'package:budgetti/core/services/pending_transaction_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final persistenceServiceProvider = Provider<PersistenceService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return PersistenceService(prefs);
});

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService();
});

final googleDriveServiceProvider = Provider<GoogleDriveService>((ref) {
  final authService = ref.watch(googleAuthServiceProvider);
  return GoogleDriveService(authService);
});

final sheetsSyncServiceProvider = Provider<SheetsSyncService>((ref) {
  final authService = ref.watch(googleAuthServiceProvider);
  final persistence = ref.watch(persistenceServiceProvider);
  return SheetsSyncService(authService, persistence);
});

final backupServiceProvider = Provider<BackupService>((ref) {
  final db = ref.watch(databaseProvider);
  final driveService = ref.watch(googleDriveServiceProvider);
  final authService = ref.watch(googleAuthServiceProvider);
  return BackupService(db, driveService, authService);
});

// ── PocketBase sync + auth ─────────────────────────────────────────────────
final pocketbaseInstanceProvider = Provider<pb.PocketBase>((ref) {
  final persistence = ref.watch(persistenceServiceProvider);
  final store = pb.AsyncAuthStore(
    save: persistence.setPbAuth,
    initial: persistence.getPbAuth(),
  );
  return pb.PocketBase(persistence.getServerUrl(), authStore: store);
});

final pocketbaseClientProvider = Provider<PocketBaseSyncClient>((ref) {
  return PocketBaseSyncClient(ref.watch(pocketbaseInstanceProvider));
});

final pocketBaseSyncServiceProvider = Provider<PocketBaseSyncService>((ref) {
  final client = ref.watch(pocketbaseClientProvider);
  final db = ref.watch(databaseProvider);
  final persistence = ref.watch(persistenceServiceProvider);
  // currentUserIdProvider (not client.userId captured once): a service built
  // before login held userId '' and stamped every pulled row invisible.
  final userId = ref.watch(currentUserIdProvider);
  return PocketBaseSyncService(
    client,
    db,
    persistence,
    userId,
    afterCategoriesPull: () => backfillColorSlots(db, userId),
  );
});

/// Runs a PocketBase sync. No-ops (returns null) when no server is configured.
/// [full] + [pull]/[push] select the git-style variants (pull/push everything).
Future<SyncSummary?> performPocketBaseSync(
  WidgetRef ref, {
  bool full = false,
  bool pull = true,
  bool push = true,
}) async {
  if (ref.read(persistenceServiceProvider).getServerUrl().isEmpty) {
    return null;
  }
  return ref
      .read(pocketBaseSyncServiceProvider)
      .sync(full: full, pull: pull, push: push);
}

/// Watches the local DB and pushes to PocketBase on every change (debounced),
/// so edits reach the backend immediately without a manual "Sync now". Started
/// once at launch; kept alive for the app's lifetime.
final pocketBaseAutoSyncProvider = Provider<PocketBaseAutoSync>((ref) {
  final persistence = ref.watch(persistenceServiceProvider);
  final auto = PocketBaseAutoSync(
    db: ref.watch(databaseProvider),
    isEnabled: () => persistence.getServerUrl().isNotEmpty,
    runSync: () => ref.read(pocketBaseSyncServiceProvider).sync(),
  );
  ref.onDispose(auto.dispose);
  return auto;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(pocketbaseInstanceProvider),
    ref.watch(persistenceServiceProvider),
    ref.watch(databaseProvider),
  );
});

// Emits the PocketBase user id on login/logout. Not `void`: Riverpod drops an
// update equal to the previous one, so a second `AsyncData(null)` (logout, then
// login) never reached currentUserIdProvider and the sync service kept stamping
// pulled rows with the pre-login id.
final authStateProvider = StreamProvider<String?>((ref) {
  final auth = ref.watch(authServiceProvider);
  return auth.changes.map((_) => auth.pbUserId);
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final ocrServiceProvider = Provider<OcrService>((ref) {
  return OcrService();
});

final importServiceProvider = Provider<ImportService>((ref) {
  return ImportService();
});

// Current user id: the PocketBase auth id once logged in (read from the
// persisted store, so it's available offline), else the stable per-install
// local id resolved at startup. Rebuilds on login/logout.
final currentUserIdProvider = Provider<String>((ref) {
  ref.watch(authStateProvider);
  final pbId = ref.watch(authServiceProvider).pbUserId;
  if (pbId != null && pbId.isNotEmpty) return pbId;
  return ref.watch(persistenceServiceProvider).getLocalUserId();
});

final financeServiceProvider = Provider<FinanceService>((ref) {
  final db = ref.watch(databaseProvider);
  // Watch currentUserIdProvider so this recreates when user changes
  final userId = ref.watch(currentUserIdProvider);
  return FinanceService(
    db,
    userId,
    // Its own NotificationLogic over a plain service (the check only reads):
    // notificationLogicProvider watches this provider, so reading it from
    // here would be a cycle.
    checkBudget: NotificationLogic(
      ref.watch(notificationServiceProvider),
      FinanceService(db, userId),
      ref.watch(persistenceServiceProvider),
    ).checkBudgetAlerts,
    sheets: ref.watch(sheetsSyncServiceProvider),
  );
});

final gmailServiceProvider = Provider<GmailService>((ref) {
  final authService = ref.watch(googleAuthServiceProvider);
  return GmailService(authService);
});

/// Bridge to the Android notification listener: permission check and the
/// deep-link to the system screen that grants it.
final notificationListenerProvider = Provider<NotificationListenerService>((
  ref,
) {
  return const NotificationListenerService();
});

final bankSyncServiceProvider = Provider<BankSyncService>((ref) {
  final db = ref.watch(databaseProvider);
  final gmail = ref.watch(gmailServiceProvider);
  final userId = ref.watch(currentUserIdProvider);
  return BankSyncService(
    db,
    gmail,
    userId,
    persistence: ref.watch(persistenceServiceProvider),
  );
});

final pendingTransactionServiceProvider = Provider<PendingTransactionService>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  final finance = ref.watch(financeServiceProvider);
  return PendingTransactionService(
    db,
    finance,
    ref.watch(persistenceServiceProvider),
  );
});

/// Live list of email-derived drafts awaiting review.
final pendingTransactionsProvider = StreamProvider<List<PendingTransaction>>((
  ref,
) {
  return ref.watch(pendingTransactionServiceProvider).watchPending();
});

/// Count of pending drafts, for the review shortcut banner.
final pendingTransactionsCountProvider = Provider<int>((ref) {
  return ref
      .watch(pendingTransactionsProvider)
      .maybeWhen(data: (list) => list.length, orElse: () => 0);
});

/// Transaction-looking emails the parser couldn't read, for the inbox notice.
final skippedEmailsProvider = StreamProvider<List<PendingTransaction>>((ref) {
  return ref.watch(pendingTransactionServiceProvider).watchSkipped();
});

/// Everything waiting in the review inbox: drafts to approve plus messages the
/// parser could not read. What the History banner lists and the nav badge counts.
final reviewInboxCountProvider = Provider<int>((ref) {
  final skipped = ref
      .watch(skippedEmailsProvider)
      .maybeWhen(data: (s) => s.length, orElse: () => 0);
  return ref.watch(pendingTransactionsCountProvider) + skipped;
});

/// The euro value of a foreign-currency draft, an estimate at the ECB's daily
/// rate (null when offline). A provider so the review inbox can be tested without
/// the network.
final euroEstimatorProvider =
    Provider<Future<double?> Function(double amount, String currency)>(
      (ref) =>
          (amount, currency) => euroEstimate(amount, currency),
    );

/// What the owner did in the review inbox today: how many drafts went into the
/// ledger and how many were dropped. Counted here, in memory, because a draft keeps
/// no moment of its decision; it starts again at midnight and when the app does
/// (ponytail: a `decidedAt` column would make it last, for a sentence on an empty
/// screen).
typedef ReviewTally = ({DateTime day, int booked, int ignored});

class ReviewTallyNotifier extends Notifier<ReviewTally> {
  @override
  ReviewTally build() => (day: _today(), booked: 0, ignored: 0);

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// The tally of today: a new day starts from nothing.
  ReviewTally get today => state.day == _today()
      ? state
      : (day: _today(), booked: 0, ignored: 0);

  void add({int booked = 0, int ignored = 0}) {
    final t = today;
    state = (
      day: t.day,
      booked: (t.booked + booked).clamp(0, 1 << 30),
      ignored: (t.ignored + ignored).clamp(0, 1 << 30),
    );
  }
}

final reviewTallyProvider = NotifierProvider<ReviewTallyNotifier, ReviewTally>(
  ReviewTallyNotifier.new,
);

/// The existing transaction a flagged draft may duplicate, for the compare UI.
final duplicateSourceTxProvider =
    FutureProvider.family<db.Transaction?, String>((ref, txId) {
      return ref
          .watch(pendingTransactionServiceProvider)
          .getTransactionById(txId);
    });

// Watched, not Future-cached: rows also arrive from PocketBase sync (launch,
// pull-to-refresh, background task + resume), and a FutureProvider only
// re-ran on manual invalidation — the dashboard balance went stale after
// every sync while the transaction list beside it updated.
final accountsProvider = StreamProvider<List<Account>>((ref) {
  return ref.watch(financeServiceProvider).watchAccounts();
});

/// Rolling 12-month window — the unbounded full-table watch fed six
/// aggregators, and every emission re-mapped every row on the UI isolate.
/// Everything these aggregators compute looks at the last 12 months at most;
/// the stats year picker and the installment screens have their own scoped
/// variants ([periodTransactionsProvider], [installmentTransactionsProvider]).
final transactionsProvider = StreamProvider.family<List<Transaction>, String?>((
  ref,
  accountId,
) {
  final service = ref.watch(financeServiceProvider);
  final now = DateTime.now();
  return service.watchTransactions(
    accountId: accountId,
    startDate: DateTime(now.year, now.month - 11, 1),
  );
});

/// Stats periods can reach further back than the rolling window — this
/// family scopes the watch to exactly the selected year (month filtering
/// happens client-side, as before).
final periodTransactionsProvider =
    StreamProvider.family<List<Transaction>, StatsPeriod>((ref, period) {
      final service = ref.watch(financeServiceProvider);
      return service.watchTransactions(
        startDate: DateTime(period.year, 1, 1),
        endDate: DateTime(period.year, 12, 31, 23, 59, 59, 999),
      );
    });

/// Linked payments + attach-a-payment candidates for the installment screens,
/// without watching (and re-mapping) the whole ledger.
final installmentTransactionsProvider = StreamProvider<List<Transaction>>((
  ref,
) {
  return ref.watch(financeServiceProvider).watchInstallmentRelevant();
});

/// Shared expenses and reimbursements, raw and with no date window — the one
/// source of the receivables ([transactionsProvider] is a 12-month window, and
/// `ownView` would drop the reimbursements they sum).
final shareTransactionsProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(financeServiceProvider).watchShareRelevant();
});

/// What the others owe on each shared expense, by expense id: owed, received,
/// outstanding. An expense with a reimbursement surplus is in it with a negative outstanding.
final receivablesProvider = Provider<AsyncValue<Map<String, Receivable>>>((
  ref,
) {
  return ref.watch(shareTransactionsProvider).whenData((rows) => {
    // ponytail: rescans the rows per expense; a map by reimbursesId if the
    // shared rows of one person ever grow past a few hundred.
    for (final t in rows)
      if (t.isExpense && t.othersShare > 0) t.id: receivable(t, rows),
  });
});

/// The data of the "To receive" panel: the shared expenses with money still
/// outstanding, newest first (the stream's order), and the total still owed.
/// An expense with a reimbursement surplus is left out and never lowers the total.
final toReceiveProvider =
    Provider<AsyncValue<({double total, List<Transaction> expenses})>>((ref) {
      final rows = ref.watch(shareTransactionsProvider).value ?? const [];
      return ref.watch(receivablesProvider).whenData((byId) {
        final expenses = [
          for (final t in rows)
            if ((byId[t.id]?.outstanding ?? 0) > 0) t,
        ];
        // Whole cents: the outstanding figures are already round2, so their
        // integer sum / 100 is exactly the round2 of the float sum.
        final cents = expenses.fold<int>(
          0,
          (s, t) => s + (byId[t.id]!.outstanding * 100).round(),
        );
        return (total: cents / 100, expenses: expenses);
      });
    });

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(financeServiceProvider).watchCategories();
});

final tagsProvider = StreamProvider<List<Tag>>((ref) {
  return ref.watch(financeServiceProvider).watchTags();
});

final budgetsProvider = StreamProvider<List<Budget>>((ref) {
  return ref.watch(financeServiceProvider).watchBudgets();
});

/// Live installment plans (all of them — active/settled is derived per plan).
final installmentsProvider = StreamProvider<List<Installment>>((ref) {
  return ref.watch(financeServiceProvider).watchInstallments();
});

/// Total still owed across the plans that aren't settled yet — the figure the
/// dashboard card and the screen header both show.
final installmentsOwedProvider = Provider<double>((ref) {
  final plans = ref.watch(installmentsProvider).value ?? const [];
  return plans.fold<double>(0, (s, p) => s + p.remainingAmount());
});

// The Partita IVA sources. Streams, never FutureProviders, for the reason in
// the comment above [accountsProvider]: rows arrive from sync, and nobody
// invalidates these by hand.

/// The one live profile; `null` = none yet.
final pivaProfileProvider = StreamProvider<PivaProfileData?>((ref) {
  return ref.watch(financeServiceProvider).watchPivaProfile();
});

final pivaPaymentsProvider = StreamProvider<List<PivaPaymentData>>((ref) {
  return ref.watch(financeServiceProvider).watchPivaPayments();
});

/// Every income row of the ledger, no date window (see
/// [FinanceService.watchPivaIncome]).
final pivaTransactionsProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(financeServiceProvider).watchPivaIncome();
});

/// The Partita IVA calendar around today (paid rows included), for the Home's
/// lamp, key and "In arrivo"; empty without a profile or while a source loads.
/// The clock is read once per derivation, like [pivaViewProvider].
final pivaDeadlinesProvider = Provider<List<PivaDeadline>>((ref) {
  final profile = ref.watch(pivaProfileProvider).value;
  final payments = ref.watch(pivaPaymentsProvider).value;
  final txns = ref.watch(pivaTransactionsProvider).value;
  if (profile == null || payments == null || txns == null) return const [];
  return deadlines(profile, txns, payments, DateTime.now());
});

/// The date of the first live transaction of any type; `null` = empty ledger.
/// What `askDeclaredIncome` and `ledgerCovers` take (the income rows alone
/// would put the start too late).
final pivaLedgerStartProvider = StreamProvider<DateTime?>((ref) {
  return ref.watch(financeServiceProvider).watchLedgerStart();
});

/// The year the Partita IVA screen shows. A provider, not widget state, so it
/// survives leaving and re-entering the screen.
class PivaYearNotifier extends Notifier<int> {
  @override
  int build() => DateTime.now().year;

  void set(int year) => state = year;
}

final pivaYearProvider = NotifierProvider<PivaYearNotifier, int>(
  PivaYearNotifier.new,
);

/// [year] of the profile as the screen shows it; `AsyncData(null)` = no profile.
/// Riverpod keeps the value until one of the three sources emits, so widget
/// rebuilds recompute nothing; `now` is read once per derivation. The ledger's
/// start is read as an input, not waited for: null while it loads (or fails),
/// which only hides the delta of a year the ledger might not cover, and the view
/// is derived again when it arrives — a start that never comes must not blank
/// the screen.
final pivaViewProvider =
    Provider.family<AsyncValue<PivaYearView?>, int>((ref, year) {
      final profileAsync = ref.watch(pivaProfileProvider);
      final paymentsAsync = ref.watch(pivaPaymentsProvider);
      final txnsAsync = ref.watch(pivaTransactionsProvider);
      final ledgerStart = ref.watch(pivaLedgerStartProvider).value;

      return profileAsync.when(
        loading: () => const AsyncLoading(),
        error: AsyncError.new,
        data: (profile) => paymentsAsync.when(
          loading: () => const AsyncLoading(),
          error: AsyncError.new,
          data: (payments) => txnsAsync.when(
            loading: () => const AsyncLoading(),
            error: AsyncError.new,
            data: (txns) => AsyncData(
              profile == null
                  ? null
                  : pivaYearView(
                      profile,
                      txns,
                      payments,
                      year,
                      DateTime.now(),
                      ledgerStart: ledgerStart,
                    ),
            ),
          ),
        ),
      );
    });

/// Local profile (username, currency, avatar, email). Single user — no cloud.
/// Kept as a FutureProvider so existing `.when`/`.value` callers keep working.
final userProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  ref.watch(authStateProvider);
  final persistence = ref.watch(persistenceServiceProvider);
  final auth = ref.watch(authServiceProvider);
  return {
    'username': persistence.getUsername(),
    'email': auth.email,
    'currency': persistence.getCurrency(),
    'avatar_url': persistence.getAvatarPath(),
  };
});

final currencyProvider = Provider<NumberFormat>((ref) {
  final profileAsync = ref.watch(userProfileProvider);
  // Watch the UI language so decimal separators follow it (1.234,56 vs 1,234.56).
  final language = ref.watch(localeSettingsProvider).language;
  return NumberFormat.simpleCurrency(
    name: profileAsync.value?['currency'] ?? 'EUR',
    locale: language == 'system' ? null : language,
  );
});

class BalanceVisibility extends Notifier<bool> {
  @override
  bool build() {
    final persistenceService = ref.read(persistenceServiceProvider);
    return persistenceService.getBalanceVisibility();
  }

  void toggle() async {
    final newValue = !state;
    state = newValue;
    final persistenceService = ref.read(persistenceServiceProvider);
    await persistenceService.setBalanceVisibility(newValue);
  }
}

final balanceVisibilityProvider = NotifierProvider<BalanceVisibility, bool>(
  BalanceVisibility.new,
);

/// The appearance a phone can choose: light, dark or the system's, and whether
/// the dark body is pure black. (Palettes, Monet and the glass skin are gone: a
/// phone that had stored one just never reads it.)
class ThemeSettings {
  final ThemeMode mode;
  final bool amoled;

  const ThemeSettings({required this.mode, required this.amoled});

  ThemeSettings copyWith({ThemeMode? mode, bool? amoled}) =>
      ThemeSettings(mode: mode ?? this.mode, amoled: amoled ?? this.amoled);
}

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  @override
  ThemeSettings build() {
    final p = ref.read(persistenceServiceProvider);
    return ThemeSettings(
      mode: switch (p.getThemeBrightness()) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      },
      amoled: p.getThemeAmoled(),
    );
  }

  Future<void> setMode(ThemeMode v) async {
    state = state.copyWith(mode: v);
    final s = switch (v) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await ref.read(persistenceServiceProvider).setThemeBrightness(s);
  }

  Future<void> setAmoled(bool v) async {
    state = state.copyWith(amoled: v);
    await ref.read(persistenceServiceProvider).setThemeAmoled(v);
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );

/// UI language: 'system' follows the OS, otherwise a supported locale.
/// [resolve] maps to the `Locale` handed to MaterialApp (null = system).
class LocaleSettings {
  final String language; // 'system' | 'en' | 'it'
  const LocaleSettings(this.language);

  Locale? resolve() => language == 'system' ? null : Locale(language);
}

class LocaleSettingsNotifier extends Notifier<LocaleSettings> {
  @override
  LocaleSettings build() =>
      LocaleSettings(ref.read(persistenceServiceProvider).getUiLanguage());

  Future<void> setLanguage(String v) async {
    state = LocaleSettings(v);
    await ref.read(persistenceServiceProvider).setUiLanguage(v);
  }
}

final localeSettingsProvider =
    NotifierProvider<LocaleSettingsNotifier, LocaleSettings>(
      LocaleSettingsNotifier.new,
    );

class TransactionFilterState {
  final DateTimeRange? dateRange;
  final List<String> categories;
  final List<String> tags;

  TransactionFilterState({
    this.dateRange,
    this.categories = const [],
    this.tags = const [],
  });

  TransactionFilterState copyWith({
    DateTimeRange? Function()? dateRange,
    List<String>? categories,
    List<String>? tags,
  }) {
    return TransactionFilterState(
      dateRange: dateRange != null ? dateRange() : this.dateRange,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
    );
  }
}

class TransactionFiltersNotifier extends Notifier<TransactionFilterState> {
  /// The day the default range was last set for.
  late DateTime _defaultFor;

  @override
  TransactionFilterState build() {
    _defaultFor = DateTime.now();
    return TransactionFilterState(dateRange: _defaultRange(_defaultFor));
  }

  static DateTimeRange _defaultRange(DateTime now) {
    final r = defaultFilterRange(now);
    return DateTimeRange(start: r.start, end: r.end);
  }

  /// The default period ends today and the process outlives midnight: while the
  /// owner has not picked another range, move it on to [now]'s day (called when
  /// the app resumes). ponytail: a day that turns while the app stays in the
  /// foreground is not caught, the next resume does.
  void rollDefaultRange(DateTime now) {
    if (state.dateRange != _defaultRange(_defaultFor)) return;
    _defaultFor = now;
    state = state.copyWith(dateRange: () => _defaultRange(now));
  }

  void setDateRange(DateTimeRange? range) {
    // Filter ranges are calendar dates. Entries carry a time-of-day (bank
    // drafts, same-day manual entries), so an end at midnight would drop the
    // range's last day everywhere the range is applied.
    final normalized = range == null
        ? null
        : DateTimeRange(
            start: DateTime(
              range.start.year,
              range.start.month,
              range.start.day,
            ),
            end: DateTime(
              range.end.year,
              range.end.month,
              range.end.day,
              23,
              59,
              59,
              999,
            ),
          );
    state = state.copyWith(dateRange: () => normalized);
  }

  void toggleCategory(String category) {
    final categories = List<String>.from(state.categories);
    if (categories.contains(category)) {
      categories.remove(category);
    } else {
      categories.add(category);
    }
    state = state.copyWith(categories: categories);
  }

  void toggleTag(String tag) {
    final tags = List<String>.from(state.tags);
    if (tags.contains(tag)) {
      tags.remove(tag);
    } else {
      tags.add(tag);
    }
    state = state.copyWith(tags: tags);
  }

  /// Back to what Movimenti opens on: the current month, no category, no tag.
  void reset([DateTime? now]) {
    _defaultFor = now ?? DateTime.now();
    state = TransactionFilterState(dateRange: _defaultRange(_defaultFor));
  }
}

final transactionFiltersProvider =
    NotifierProvider<TransactionFiltersNotifier, TransactionFilterState>(
      TransactionFiltersNotifier.new,
    );

/// The Movimenti rows that are selected, by id. Here and not in the screen
/// because the bar at the bottom of the shell steps aside while there is one.
class TransactionSelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  void selectAll(Iterable<String> ids) => state = {...ids};

  void clear() {
    if (state.isNotEmpty) state = const {};
  }
}

final transactionSelectionProvider =
    NotifierProvider<TransactionSelectionNotifier, Set<String>>(
      TransactionSelectionNotifier.new,
    );

/// The ledger's search box: null = closed, '' = open and empty. One source of
/// truth, so the field in the app bar and the list it filters can't disagree.
class TransactionSearchNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String query) => state = query;
  void close() => state = null;
}

final transactionSearchProvider =
    NotifierProvider<TransactionSearchNotifier, String?>(
      TransactionSearchNotifier.new,
    );

/// Movimenti has something Back ends before it leaves the tab: a selection or
/// a search. The screen's own `PopScope` does the ending; the shell reads this
/// to tell the app a route holds Back (see `ScaffoldWithNavBar`).
final movimentiHoldsBackProvider = Provider<bool>(
  (ref) =>
      ref.watch(transactionSelectionProvider).isNotEmpty ||
      (ref.watch(transactionSearchProvider) ?? '').isNotEmpty,
);

final paginatedTransactionsProvider =
    NotifierProvider<PaginatedTransactionsNotifier, PaginatedTransactionsState>(
      PaginatedTransactionsNotifier.new,
    );

class FilteredTotals {
  final double income;
  final double expense;
  final int count;

  /// The expenses among the [count] rows: what [averageSpend] divides by.
  final int expenseCount;

  const FilteredTotals({
    required this.income,
    required this.expense,
    required this.count,
    required this.expenseCount,
  });

  /// To the cent, and never -0.0 (it would read "-0,00").
  double get net {
    final cents = ((income - expense) * 100).round() / 100;
    return cents == 0 ? 0.0 : cents;
  }

  /// What one expense of these rows cost on average (the owner's share); 0 when
  /// there is none.
  double get averageSpend => expenseCount == 0 ? 0 : expense / expenseCount;

  static const empty =
      FilteredTotals(income: 0, expense: 0, count: 0, expenseCount: 0);
}

/// SQL aggregate over the same filter as the ledger page query — the display's
/// totals used to re-filter the full 12-month watch in memory on every
/// emission. (income, expense, count) with the model's classifier: non-transfer
/// by sign, transfers excluded.
final filteredTotalsProvider = StreamProvider<FilteredTotals>((ref) {
  final filters = ref.watch(transactionFiltersProvider);
  final walletId = ref.watch(selectedWalletIdProvider);
  final search = ref.watch(
    transactionSearchProvider.select((q) => (q ?? '').trim()),
  );
  return ref
      .watch(financeServiceProvider)
      .watchTotals(
        accountId: walletId,
        startDate: filters.dateRange?.start,
        endDate: filters.dateRange?.end,
        categories: filters.categories,
        tags: filters.tags,
        search: search,
      )
      .map(
        (t) => FilteredTotals(
          income: t.$1,
          expense: t.$2,
          count: t.$3,
          expenseCount: t.$4,
        ),
      );
});

final categoryMapProvider = Provider<Map<String, Category>>((ref) {
  final categories = ref.watch(categoriesProvider).value ?? [];
  return {for (var c in categories) c.name: c};
});

final tagMapProvider = Provider<Map<String, Tag>>((ref) {
  final tags = ref.watch(tagsProvider).value ?? [];
  return {for (var t in tags) t.name: t};
});

final accountMapProvider = Provider<Map<String, Account>>((ref) {
  final accounts = ref.watch(accountsProvider).value ?? [];
  return {for (var a in accounts) a.id: a};
});

// Cache providers for colors and icons to avoid per-frame allocations.
// Both resolve through core/theme/ledger_style.dart rather than the stored
// colorHex/iconCode — see that file for why.
final categoryColorCacheProvider =
    Provider.family<Map<String, Color>, Brightness>((ref, brightness) {
      final categories = ref.watch(categoriesProvider).value ?? [];
      return buildCategoryColors([
        for (final c in categories)
          (id: c.id, name: c.name, type: c.type, slot: c.colorSlot),
      ], brightness);
    });

final categoryIconCacheProvider = Provider<Map<String, IconData>>((ref) {
  final categories = ref.watch(categoriesProvider).value ?? [];
  return {
    for (var c in categories)
      c.name: categoryIcon(
        c.name,
        iconCode: c.iconCode,
        isIncome: c.type == 'income',
      ),
  };
});

final tagColorCacheProvider = Provider<Map<String, Color>>((ref) {
  final tags = ref.watch(tagsProvider).value ?? [];
  return {for (var t in tags) t.name: Color(t.colorHex)};
});

final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final accountsAsync = ref.watch(accountsProvider);
  final transactionsAsync = ref.watch(transactionsProvider(null));

  return transactionsAsync.when(
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
    data: (transactions) => accountsAsync.when(
      loading: () => const AsyncLoading(),
      error: AsyncError.new,
      data: (accounts) => AsyncData(dashboardStats(transactions, accounts)),
    ),
  );
});

final monthlyNetFlowHistoryProvider = Provider<List<double>>((ref) {
  final transactions = ref.watch(transactionsProvider(null)).value ?? [];
  return monthlyNetFlow(ownView(transactions));
});

final budgetMapProvider = Provider<Map<String, Budget>>((ref) {
  final budgets = ref.watch(budgetsProvider).value ?? [];
  return {for (var b in budgets) b.category: b};
});

final budgetStatsProvider = Provider<AsyncValue<Map<String, double>>>((ref) {
  return ref
      .watch(transactionsProvider(null))
      .whenData((txs) => categorySpendForMonth(ownView(txs)));
});

final statsDataProvider = Provider.family<AsyncValue<StatsData>, StatsPeriod>((
  ref,
  period,
) {
  return ref
      .watch(periodTransactionsProvider(period))
      .whenData((txs) => statsForPeriod(ownView(txs), period));
});

class ChartGranularityNotifier extends Notifier<ChartGranularity> {
  @override
  ChartGranularity build() => ChartGranularity.daily;

  void set(ChartGranularity value) => state = value;
}

final chartGranularityProvider =
    NotifierProvider<ChartGranularityNotifier, ChartGranularity>(
      ChartGranularityNotifier.new,
    );

final chartsDataProvider = Provider<AsyncValue<ChartSeries>>((ref) {
  final granularity = ref.watch(chartGranularityProvider);
  final period = ref.watch(selectedStatsPeriodProvider);
  return ref
      .watch(periodTransactionsProvider(period))
      .whenData((txs) => chartSeries(ownView(txs), period, granularity));
});

class PaginatedTransactionsState {
  final List<Transaction> transactions;
  final bool isLoading;
  final bool hasMore;
  final int offset;
  final bool isRefreshing;
  final String? error;

  PaginatedTransactionsState({
    required this.transactions,
    required this.isLoading,
    required this.hasMore,
    required this.offset,
    this.isRefreshing = false,
    this.error,
  });

  PaginatedTransactionsState copyWith({
    List<Transaction>? transactions,
    bool? isLoading,
    bool? hasMore,
    int? offset,
    bool? isRefreshing,
    String? error,
  }) {
    return PaginatedTransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      offset: offset ?? this.offset,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error,
    );
  }
}

class PaginatedTransactionsNotifier
    extends Notifier<PaginatedTransactionsState> {
  static const int _limit = 100;

  /// Bumped by every fetch: an older one still in flight when a newer starts
  /// (a filter change, a write mid-scroll) is dropped instead of overwriting.
  int _gen = 0;
  Timer? _debounce;

  @override
  PaginatedTransactionsState build() {
    // Watch filters and wallet - this triggers build() when they change
    ref.watch(transactionFiltersProvider);
    ref.watch(selectedWalletIdProvider);
    final service = ref.watch(financeServiceProvider);
    _gen++;

    // Listen, don't watch: typing refetches in place instead of rebuilding to
    // the empty loading state, so the list doesn't flash a skeleton per key.
    ref.listen(transactionSearchProvider, (prev, next) {
      if ((prev ?? '').trim() != (next ?? '').trim()) refresh();
    });

    // The list is a snapshot of a query, so it has to hear about every write
    // to the table itself — no caller has to remember to invalidate it.
    // Debounced so an import of hundreds of rows refetches once at the end.
    final sub = service.transactionUpdates().listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 100), refresh);
    });
    ref.onDispose(() {
      _debounce?.cancel();
      sub.cancel();
    });

    // Use microtask to avoid side-effects during build
    Future.microtask(refresh);

    return PaginatedTransactionsState(
      transactions: [],
      isLoading: true,
      hasMore: true,
      offset: 0,
    );
  }

  Future<void> refresh() => _fetch(append: false);

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    await _fetch(append: true);
  }

  Future<void> _fetch({required bool append}) async {
    // Claim the in-flight flag synchronously: loadMore's guard reads it, and
    // without this two rapid calls both fetched from the same offset and
    // appended the same page twice.
    final gen = ++_gen;
    final loaded = state.transactions.length;
    // A refresh re-reads everything already on screen, not just page one, so
    // a write mid-scroll doesn't collapse the list back to 100 rows.
    final want = append || loaded < _limit ? _limit : loaded;
    // NOTE: We don't clear transactions here to avoid skeleton flickering
    state = state.copyWith(isLoading: true, isRefreshing: !append);
    final filters = ref.read(transactionFiltersProvider);
    final walletId = ref.read(selectedWalletIdProvider);
    final search = ref.read(transactionSearchProvider);
    final service = ref.read(financeServiceProvider);

    try {
      final rows = await service.getTransactions(
        accountId: walletId,
        startDate: filters.dateRange?.start,
        endDate: filters.dateRange?.end,
        categories: filters.categories,
        tags: filters.tags,
        search: search,
        limit: want,
        offset: append ? loaded : 0,
      );
      if (!ref.mounted || gen != _gen) return;

      state = state.copyWith(
        transactions: append ? [...state.transactions, ...rows] : rows,
        isLoading: false,
        isRefreshing: false,
        offset: (append ? loaded : 0) + rows.length,
        hasMore: rows.length == want,
      );
    } catch (e) {
      if (!ref.mounted || gen != _gen) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        hasMore: false,
        error: e.toString(),
      );
    }
  }
}

class SelectedWalletId extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

class SelectedStatsPeriodNotifier extends Notifier<StatsPeriod> {
  @override
  StatsPeriod build() =>
      StatsPeriod(year: DateTime.now().year, month: DateTime.now().month);

  /// Statistiche's ruler and segments work in its own `now`, so it hands over the period whole.
  void set(StatsPeriod period) => state = period;
}

final selectedStatsPeriodProvider =
    NotifierProvider<SelectedStatsPeriodNotifier, StatsPeriod>(
      SelectedStatsPeriodNotifier.new,
    );

enum StatsScope { all, expenses, income }

class StatsScopeNotifier extends Notifier<StatsScope> {
  @override
  StatsScope build() => StatsScope.expenses;

  void set(StatsScope value) => state = value;
}

final statsScopeProvider = NotifierProvider<StatsScopeNotifier, StatsScope>(
  StatsScopeNotifier.new,
);

/// The account Statistiche reads, null = all of them. Its own, not Movimenti's:
/// choosing one there must not change what the figures here are.
class StatsAccountNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final statsAccountProvider = NotifierProvider<StatsAccountNotifier, String?>(
  StatsAccountNotifier.new,
);

/// The raw rows Statistiche reads between [start] and [end] (`statsWindow` /
/// `categoryWindow` in `stats_rules.dart`), of one account or of all. The
/// screens apply `ownView` once on them.
final statsRowsProvider =
    StreamProvider.family<
      List<Transaction>,
      ({DateTime start, DateTime end, String? accountId})
    >((ref, w) {
      return ref
          .watch(financeServiceProvider)
          .watchTransactions(
            accountId: w.accountId,
            startDate: w.start,
            endDate: w.end,
          );
    });

final selectedWalletIdProvider = NotifierProvider<SelectedWalletId, String?>(
  SelectedWalletId.new,
);
