import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter_test/flutter_test.dart';

/// The count strings of the sync snackbars and the sync-setup screen: "1 nuovi
/// movimenti" read wrong, so each says one thing at 1 and another otherwise.
void main() {
  final en = AppLocalizationsEn();
  final it = AppLocalizationsIt();

  test('new drafts', () {
    expect(it.setNewDrafts(1), '1 nuovo movimento da rivedere');
    expect(it.setNewDrafts(2), '2 nuovi movimenti da rivedere');
    expect(en.setNewDrafts(1), '1 new transaction to review');
    expect(en.setNewDrafts(2), '2 new transactions to review');
  });

  test('unrecognized notifications and e-mails', () {
    expect(it.setUnreadNotifications(1), '1 notifica non riconosciuta');
    expect(it.setUnreadNotifications(2), '2 notifiche non riconosciute');
    expect(en.setUnreadNotifications(1), '1 unrecognized notification');
    expect(en.setUnreadNotifications(2), '2 unrecognized notifications');
    expect(it.setUnreadEmails(1), '1 email non riconosciuta');
    expect(it.setUnreadEmails(2), '2 email non riconosciute');
    expect(en.setUnreadEmails(1), '1 unrecognized email');
    expect(en.setUnreadEmails(2), '2 unrecognized emails');
  });

  test('statement import counts', () {
    expect(it.setCountAlreadyPresent(1), '1 già presente');
    expect(it.setCountAlreadyPresent(2), '2 già presenti');
    expect(it.setCountUnreadableRows(1), '1 riga illeggibile');
    expect(it.setCountUnreadableRows(2), '2 righe illeggibili');
    expect(en.setCountUnreadableRows(1), '1 unreadable row');
    expect(en.setCountUnreadableRows(2), '2 unreadable rows');
  });

  test('days to scan', () {
    expect(it.setDaysCount(1), '1 giorno');
    expect(it.setDaysCount(30), '30 giorni');
    expect(en.setDaysCount(1), '1 day');
    expect(en.setDaysCount(30), '30 days');
  });

  test('days left when the budget is used up', () {
    expect(
      it.budgetOverDaysLeft(1),
      'Hai finito il budget con 1 giorno ancora davanti.',
    );
    expect(
      it.budgetOverDaysLeft(17),
      'Hai finito il budget con 17 giorni ancora davanti.',
    );
    expect(
      en.budgetOverDaysLeft(1),
      'You have used up the budget with 1 day still ahead.',
    );
    expect(
      en.budgetOverDaysLeft(17),
      'You have used up the budget with 17 days still ahead.',
    );
  });

  test('sync setup: how many transactions', () {
    expect(it.authUseServerDataSubtitle(1),
        'Scarica 1 movimento su questo telefono');
    expect(it.authUseServerDataSubtitle(1248),
        'Scarica 1.248 movimenti su questo telefono');
    expect(en.authUseServerDataSubtitle(1),
        'Downloads 1 transaction to this phone');
    expect(en.authUseServerDataSubtitle(2),
        'Downloads 2 transactions to this phone');
    expect(it.authUploadDeviceDataSubtitle(1), 'Invia 1 movimento al server');
    expect(en.authUploadDeviceDataSubtitle(2),
        'Sends 2 transactions to the server');
    // the unit under a count on the first-sync display
    expect(it.authTransactionsUnit(1), 'movimento');
    expect(it.authTransactionsUnit(0), 'movimenti');
    expect(en.authTransactionsUnit(1), 'transaction');
  });

  test('import, linked payments and the recent list', () {
    expect(en.importSuccess(1), 'Successfully imported 1 transaction');
    expect(en.importSuccess(2), 'Successfully imported 2 transactions');
    expect(it.importSuccess(1), 'Movimenti importati: 1');
    expect(it.instPaidLinked(7, 24, 1), '7/24 pagate, 1 collegata');
    expect(it.instPaidLinked(7, 24, 6), '7/24 pagate, 6 collegate');
    expect(en.instPaidLinked(7, 24, 1), '7/24 paid, 1 linked');
    expect(it.instMonthlyActive('185', 1), '185 al mese, 1 piano attivo.');
    expect(it.instMonthlyActive('185', 2), '185 al mese, 2 piani attivi.');
    expect(it.instPreview(1, '90', 'marzo'), '1 rata da 90, l\'ultima a marzo.');
    expect(it.instPreview(12, '90', 'marzo'), '12 rate da 90, l\'ultima a marzo.');
    expect(it.dashLastCount(1), 'Ultima');
    expect(it.dashLastCount(5), 'Ultimi 5');
    expect(en.dashLastCount(1), 'Last 1');
    expect(en.dashLastCount(5), 'Last 5');
  });

  test('zero is plural', () {
    expect(it.setNewDrafts(0), '0 nuovi movimenti da rivedere');
    expect(en.setNewDrafts(0), '0 new transactions to review');
  });
}
