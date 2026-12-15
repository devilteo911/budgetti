import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The History icon carries what the History banner lists: drafts awaiting
/// review plus messages the parser could not read.
void main() {
  PendingTransaction row(String id) => PendingTransaction(
        id: id,
        gmailMessageId: id,
        source: 'revolut',
        emailSubject: 's',
        emailReceivedAt: DateTime(2026, 6, 24),
        parsedAmount: -10,
        parsedDescription: 'Coffee',
        parsedDate: DateTime(2026, 6, 24),
        suggestedType: 'expense',
        rawSnippet: '',
        status: 'skipped',
        createdAt: DateTime(2026, 6, 24),
        duplicateDismissed: false,
      );

  group('reviewInboxCountProvider', () {
    Future<int> count({required int pending, required int skipped}) async {
      final container = ProviderContainer(overrides: [
        pendingTransactionsCountProvider.overrideWithValue(pending),
        skippedEmailsProvider.overrideWith(
            (ref) => Stream.value([for (var i = 0; i < skipped; i++) row('s$i')])),
      ]);
      addTearDown(container.dispose);
      // Listened, so the stream provider is live; then let it deliver.
      final sub = container.listen(reviewInboxCountProvider, (_, __) {});
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return sub.read();
    }

    test('drafts and unreadable messages add up', () async {
      expect(await count(pending: 2, skipped: 3), 5);
    });

    test('either alone', () async {
      expect(await count(pending: 4, skipped: 0), 4);
      expect(await count(pending: 0, skipped: 1), 1);
    });

    test('an empty inbox is zero', () async {
      expect(await count(pending: 0, skipped: 0), 0);
    });

    test('unreadable messages still loading count as none, not an error', () {
      final container = ProviderContainer(overrides: [
        pendingTransactionsCountProvider.overrideWithValue(2),
        skippedEmailsProvider.overrideWith((ref) => const Stream.empty()),
      ]);
      addTearDown(container.dispose);

      final sub = container.listen(reviewInboxCountProvider, (_, __) {});
      expect(sub.read(), 2);
    });
  });

  group('the bottom bar slots', () {
    final l10n = AppLocalizationsEn();

    test('only the Transactions slot carries the count', () {
      final s = buildNavSlots(l10n, reviewCount: 3, onAdd: () {});

      expect([for (final x in s) x.badge], [0, 3, 0, 0, 0]);
      expect(s[1].label, 'Transactions');
    });
  });
}
