import 'dart:convert';
import 'dart:io';

import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter_test/flutter_test.dart';

/// GLOSSARY.md, "Accounts and transactions": an account is a *conto*, a
/// transaction a *movimento*, a transfer a *giroconto*, and the list of them is
/// "Movimenti", never "Storico". The ARB files are where the words live.
void main() {
  Map<String, String> arb(String name) => {
    for (final e in (jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, dynamic>).entries)
      if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String,
  };

  group('the words the glossary avoids are not in the ARB files', () {
    // "partita di giro" is the tax term for a pass-through item, not a transfer.
    String withoutTaxTerm(String s) => s.replaceAll(RegExp('partita di giro', caseSensitive: false), '');

    final banned = {
      'app_it.arb': {
        'portafoglio / portafogli': RegExp(r'portafogli?', caseSensitive: false),
        'transazione / transazioni': RegExp(r'transazion[ei]', caseSensitive: false),
        'trasferimento / trasferimenti': RegExp(r'trasferiment[oi]', caseSensitive: false),
        'giro (for a transfer)': RegExp(r'\bgiro\b', caseSensitive: false),
        'storico': RegExp(r'\bstorico\b', caseSensitive: false),
      },
      'app_en.arb': {
        'wallet': RegExp(r'\bwallets?\b', caseSensitive: false),
        'movement': RegExp(r'\bmovements?\b', caseSensitive: false),
      },
    };

    banned.forEach((file, words) {
      words.forEach((label, pattern) {
        test('$file has no "$label"', () {
          final hits = [
            for (final e in arb(file).entries)
              if (pattern.hasMatch(withoutTaxTerm(e.value))) '${e.key}: ${e.value}',
          ];
          expect(hits, isEmpty);
        });
      });
    });
  });

  group('Italian reads right with movimento (masculine) where it was transazione (feminine)', () {
    final it = AppLocalizationsIt();

    test('the list and its titles', () {
      expect(it.authNavHistory, 'Movimenti');
      expect(it.txMovements, 'Movimenti');
      expect(it.statsTransactions, 'Movimenti');
      expect(it.setAllTransactions, 'Tutti i movimenti');
      expect(it.txDeleteTransactionsTitle, 'Eliminare i movimenti?');
    });

    test('nothing yet, in each place that says it', () {
      expect(it.dashNoTransactions, 'Ancora nessun movimento');
      expect(it.setNoNewTransactions, 'Nessun nuovo movimento');
      expect(it.setNoTransactionsInFile, 'Nessun movimento trovato nel file');
      expect(it.txNoTransactionsPeriod, 'Nessun movimento in questo periodo');
      expect(it.txNoTransactionsToReview, 'Nessun movimento da rivedere');
      expect(it.statsNoTransactionsIn('dicembre'), 'Nessun movimento in dicembre.');
    });

    test('one and many', () {
      expect(it.txReviewBannerCount(1), '1 movimento da rivedere');
      expect(it.txReviewBannerCount(4), '4 movimenti da rivedere');
    });

    test('what was done to one', () {
      expect(it.txTransactionAdded, 'Movimento aggiunto');
      expect(it.txTransactionUpdated, 'Movimento aggiornato');
      expect(it.txSwipeNext, 'Scorri per il movimento successivo');
      expect(it.txNowLooksDuplicate, contains('un movimento già registrato'));
      expect(it.instMissingRates(1, 3), '1 delle 3 rate scadute finora non ha un movimento collegato.');
      expect(it.instMissingRates(2, 5), '2 delle 5 rate scadute finora non hanno un movimento collegato.');
      expect(it.txDeleteConfirm(1), 'Vuoi eliminare 1 movimento?');
      expect(it.txDeleteConfirm(3), 'Vuoi eliminare 3 movimenti?');
      expect(it.importFound(3), 'Movimenti trovati: 3');
    });

    test('an account is a conto, a transfer a giroconto', () {
      expect(it.commonWallet, 'Conto');
      expect(it.setWallets, 'Conti');
      expect(it.dashNoWallets, 'Ancora nessun conto');
      expect(it.uiAllWallets, 'Tutti i conti');
      expect(it.setNewWallet, 'Nuovo conto');
      expect(it.txSourceWallet, 'Conto di origine');
      expect(it.txDestinationWallet, 'Conto di destinazione');
      expect(it.setDeleteWalletBody('PayPal'), contains('I movimenti non verranno eliminati ma potrebbero restare senza conto'));
      expect(it.commonTransfer, 'Giroconto');
      expect(it.txNewTransfer, 'Nuovo giroconto');
      expect(it.txEditTransfer, 'Modifica giroconto');
      expect(it.txTransferDetails, 'Dettagli giroconto');
      expect(it.txBetweenYourWallets, 'Giroconto tra i tuoi conti');
    });
  });

  group('English says Account and Transaction', () {
    final en = AppLocalizationsEn();

    test('the list is Transactions, in the bar and in its heading', () {
      expect(en.txMovements, 'Transactions');
      expect(en.txMovementUndecided, 'Transaction — to decide');
    });

    test('a bank transfer is not the Transfer between your own accounts, and the login is not an account', () {
      expect(en.notifEmailReview, 'Bank transfer to review');
      expect(en.txWhatKindOfTransfer, 'What kind of bank transfer is this?');
      expect(en.setAccount, 'General');
      expect(en.authServerNoData, 'The server has no data for this user yet.');
    });

    test('an account, once and many', () {
      expect(en.commonWallet, 'Account');
      expect(en.setWallets, 'Accounts');
      expect(en.dashNoWallets, 'No accounts yet');
      expect(en.txSourceWallet, 'Source account');
      expect(en.txBetweenYourWallets, 'Between your accounts');
    });
  });
}
