// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonError => 'Errore';

  @override
  String get commonNone => 'Nessuno';

  @override
  String get commonIncome => 'Entrata';

  @override
  String get commonExpense => 'Spesa';

  @override
  String get commonTransfer => 'Giroconto';

  @override
  String get commonDate => 'Data';

  @override
  String get commonCategory => 'Categoria';

  @override
  String get commonWallet => 'Conto';

  @override
  String get commonTags => 'Tag';

  @override
  String get commonSystem => 'Sistema';

  @override
  String get authLoginFailed => 'Accesso non riuscito';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLogIn => 'Accedi';

  @override
  String get authSetServer => 'Imposta server';

  @override
  String authNameMinLength(int min) {
    return 'Il nome deve avere almeno $min caratteri';
  }

  @override
  String get authCheckingServer => 'Controllo il server…';

  @override
  String get authServerUnreachable => 'Il server non risponde.';

  @override
  String get authRetrySubtitle => 'Controlla di nuovo la connessione al server';

  @override
  String get authUseServerData => 'Usa i dati del server';

  @override
  String authUseServerDataSubtitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString movimenti',
      one: '1 movimento',
    );
    return 'Scarica $_temp0 su questo telefono';
  }

  @override
  String get authUploadDeviceData => 'Carica quelli del telefono';

  @override
  String authUploadDeviceDataSubtitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString movimenti',
      one: '1 movimento',
    );
    return 'Invia $_temp0 al server';
  }

  @override
  String get authRestoreBackup => 'Ripristina un backup';

  @override
  String get authRestoreBackupSubtitle =>
      'Da un file JSON, poi lo carica sul server';

  @override
  String get authContinueWithoutSync => 'Più tardi';

  @override
  String get authContinueWithoutSyncSubtitle =>
      'Lascia telefono e server come sono';

  @override
  String get authActionDownload => 'Download';

  @override
  String get authActionUpload => 'Caricamento';

  @override
  String get authActionRestore => 'Ripristino';

  @override
  String authActionFailed(String action, String error) {
    return '$action non riuscito: $error';
  }

  @override
  String get authProfileTitle => 'Profilo';

  @override
  String get authUser => 'Utente';

  @override
  String get authAvatarUpdated => 'Foto profilo aggiornata';

  @override
  String authAvatarSaveError(String error) {
    return 'Errore nel salvataggio dell\'immagine: $error';
  }

  @override
  String get authSignOut => 'Esci';

  @override
  String get authNavDashboard => 'Dashboard';

  @override
  String get authNavHistory => 'Movimenti';

  @override
  String get authNavStats => 'Statistiche';

  @override
  String get authNavSettings => 'Impostazioni';

  @override
  String get dashConnectivityIssue => 'Problema di connessione';

  @override
  String get dashConnectivityMessage =>
      'Impossibile raggiungere il server. Controlla la connessione.';

  @override
  String get dashSyncFailed => 'Sincronizzazione non riuscita';

  @override
  String get dashNoAccounts => 'Nessun conto trovato';

  @override
  String get dashErrorCalculatingStats =>
      'Errore nel calcolo delle statistiche';

  @override
  String get dashSetUpBudgets => 'Imposta i budget';

  @override
  String get dashSetUpBudgetsSubtitle =>
      'Traccia le spese per categoria ogni mese';

  @override
  String get dashMonthlyBudgetLabel => 'Budget mensile';

  @override
  String get dashCategoriesLabel => 'Categorie';

  @override
  String get dashNoSpendYet => 'Ancora nessuna spesa';

  @override
  String get dashTotalBalance => 'Saldo totale';

  @override
  String get dashTrend30d => '30g';

  @override
  String get dashWalletsLabel => 'Conti';

  @override
  String get dashWalletsLoadError => 'Impossibile caricare i conti';

  @override
  String get dashNoWallets => 'Ancora nessun conto';

  @override
  String dashWalletsMore(int count) {
    return 'altri $count';
  }

  @override
  String get dashStatIn => 'Entrate';

  @override
  String get dashStatOut => 'Uscite';

  @override
  String get dashStatNet => 'Netto';

  @override
  String get dashStillOwedLabel => 'Ancora da pagare';

  @override
  String dashPerMonth(String amount) {
    return '$amount al mese';
  }

  @override
  String get dashPlansLabel => 'Piani';

  @override
  String dashMorePlans(int count) {
    return '+$count altri';
  }

  @override
  String dashNextDue(String date) {
    return 'Prossima $date';
  }

  @override
  String get dashRecentLabel => 'Recenti';

  @override
  String dashLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ultimi $count',
      one: 'Ultima',
    );
    return '$_temp0';
  }

  @override
  String get dashAllLabel => 'Tutte';

  @override
  String get dashNoTransactions => 'Ancora nessun movimento';

  @override
  String get dashYesterdayShort => 'IERI';

  @override
  String dashDaysAgoShort(int days) {
    return '${days}G';
  }

  @override
  String get dashToReceive => 'Da ricevere';

  @override
  String dashOwedReceived(String owed, String received) {
    return '$owed dovuti · $received ricevuti';
  }

  @override
  String dashOpenToReceive(String title, String amount) {
    return 'Apri $title, $amount da ricevere';
  }

  @override
  String get budgetScreenTitle => 'Budget';

  @override
  String get budgetTracked => 'Tracciati';

  @override
  String get budgetUntracked => 'Senza limite';

  @override
  String get budgetNoCategories => 'Nessuna categoria di spesa';

  @override
  String get budgetEmptyHint =>
      'Aggiungi prima le categorie di spesa per iniziare a tracciare i budget.';

  @override
  String get budgetUpdated => 'Budget aggiornato';

  @override
  String budgetSaveError(String error) {
    return 'Errore nel salvataggio del budget: $error';
  }

  @override
  String get budgetMonthlyLimit => 'Limite mensile';

  @override
  String get budgetEnterLimit => 'Inserisci un limite';

  @override
  String get budgetMustBePositive => 'Deve essere positivo';

  @override
  String get budgetClear => 'Rimuovi';

  @override
  String get budgetUpdate => 'Aggiorna';

  @override
  String get budgetCleared => 'Budget rimosso';

  @override
  String budgetUsage(String month) {
    return 'Utilizzo, $month';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent di $limit';
  }

  @override
  String budgetPaceAhead(String amount) {
    return '$amount oltre il ritmo.';
  }

  @override
  String get budgetPaceUnder => 'Sotto il ritmo.';

  @override
  String budgetOverDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hai finito il budget con $days giorni ancora davanti.',
      one: 'Hai finito il budget con 1 giorno ancora davanti.',
    );
    return '$_temp0';
  }

  @override
  String get budgetOverLastDay =>
      'Hai finito il budget, e oggi è l\'ultimo giorno del mese.';

  @override
  String get budgetInstallments => 'Pagamenti a rate';

  @override
  String get budgetSortByName => 'Ordina per nome';

  @override
  String get budgetSortByUse => 'Ordina per utilizzo';

  @override
  String get budgetNoLimits => 'Nessun limite impostato';

  @override
  String get budgetNoLimitsHint =>
      'Dai un limite mensile a una categoria e qui ne segui la spesa.';

  @override
  String budgetSpentThisMonth(String amount, String month) {
    return 'A $month ne hai già spesi $amount.';
  }

  @override
  String budgetNothingSpent(String month) {
    return 'A $month non hai ancora speso niente.';
  }

  @override
  String get instScreenTitle => 'Rate';

  @override
  String get instActive => 'Attivi';

  @override
  String get instSettled => 'Estinti';

  @override
  String get instStillOwed => 'Ancora da pagare';

  @override
  String instMonthlyActive(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piani attivi',
      one: '1 piano attivo',
    );
    return '$amount al mese, $_temp0.';
  }

  @override
  String get instDeletePlanTitle => 'Eliminare il piano?';

  @override
  String instDeletePlanBody(String name) {
    return '«$name» verrà rimosso. I movimenti collegati restano nel registro.';
  }

  @override
  String instPerMo(String amount) {
    return '$amount al mese';
  }

  @override
  String get instSettledLabel => 'Estinto';

  @override
  String get instNoPlans => 'Nessun piano';

  @override
  String get instEmptyHint =>
      'Aggiungi un acquisto che stai pagando a rate mensili e qui vedi quanto ti resta da pagare.';

  @override
  String get instAddPlan => 'Aggiungi un piano';

  @override
  String instSaveError(String error) {
    return 'Errore nel salvataggio del piano: $error';
  }

  @override
  String get instNewPlan => 'Nuovo piano';

  @override
  String get instEditPlan => 'Modifica piano';

  @override
  String get instWhatFor => 'Per cosa è';

  @override
  String get instRequired => 'Obbligatorio';

  @override
  String get instTotal => 'Totale';

  @override
  String get instInvalid => 'Non valido';

  @override
  String get instMustBePositive => 'Deve essere positivo';

  @override
  String get instAtLeast1 => 'Almeno 1';

  @override
  String instAtMost(int max) {
    return 'Al massimo $max';
  }

  @override
  String get instFewer => 'Una rata in meno';

  @override
  String get instMore => 'Una rata in più';

  @override
  String get instRatesLabel => 'Rate';

  @override
  String get instPerRateHint => 'La rata mensile appare qui';

  @override
  String get instFirstRateOn => 'Prima rata il';

  @override
  String get instCategoryOptional => 'Categoria (opzionale)';

  @override
  String get instWalletOptional => 'Conto (opzionale)';

  @override
  String get instUpdatePlan => 'Aggiorna piano';

  @override
  String get instAllAccounted =>
      'Tutte le rate scadute finora sono registrate.';

  @override
  String get instUnlink => 'Scollega';

  @override
  String get instNoCandidates => 'Nessuna spesa da collegare.';

  @override
  String get instAttachPayment => 'Collega un pagamento';

  @override
  String instPaidLinked(int paid, int total, int linked) {
    String _temp0 = intl.Intl.pluralLogic(
      linked,
      locale: localeName,
      other: '$linked collegate',
      one: '1 collegata',
    );
    return '$paid/$total pagate, $_temp0';
  }

  @override
  String instRemaining(String amount) {
    return 'restano $amount';
  }

  @override
  String instNextRate(String amount, String date, String elide) {
    String _temp0 = intl.Intl.selectLogic(elide, {
      'yes': 'l\'$date',
      'other': 'il $date',
    });
    return '$amount $_temp0';
  }

  @override
  String get instMonthlyRate => 'La rata mensile';

  @override
  String instPreview(int count, String amount, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rate',
      one: '1 rata',
    );
    return '$_temp0 da $amount, l\'ultima a $month.';
  }

  @override
  String instRateSuffix(String amount) {
    return ', da $amount';
  }

  @override
  String get instLinkedPayments => 'Pagamenti collegati';

  @override
  String instLinkedOf(int linked, int due) {
    return '$linked di $due';
  }

  @override
  String instMissing(int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing rate scadute non hanno un movimento.',
      one: '1 rata scaduta non ha un movimento.',
    );
    return '$_temp0';
  }

  @override
  String get pivaTitle => 'Partita IVA';

  @override
  String get pivaSettingsSubtitle =>
      'Regime forfettario: compensi, imposta e contributi';

  @override
  String get pivaEmptyHint =>
      'Imposta la partita IVA per vedere i compensi, la stima di imposta e contributi, e le scadenze. Servono il codice ATECO, l\'anno di apertura e la cassa.';

  @override
  String get pivaTileAverage => 'Media al mese';

  @override
  String get pivaTilePayments => 'Incassi';

  @override
  String get pivaTileBest => 'Mese migliore';

  @override
  String pivaNoIncome(String year) {
    return 'Nessun incasso nel $year.';
  }

  @override
  String pivaNoIncomeHint(String categories) {
    return 'Le entrate registrate in $categories compaiono qui.';
  }

  @override
  String get pivaNoIncomeNoCategories =>
      'Scegli le categorie di entrata nel profilo e compaiono qui.';

  @override
  String get pivaReconIntegrativo => 'Contributo integrativo, da versare';

  @override
  String get pivaReconBank => 'Incassi in banca';

  @override
  String get pivaEstimateFoot =>
      'Stima dalle entrate del registro. Le cifre della commercialista la sostituiscono.';

  @override
  String pivaChartSemantics(String year, String total, String prior) {
    return 'Compensi per mese nel $year, $total in totale, a confronto con il $prior';
  }

  @override
  String get pivaProfileEdit => 'Modifica profilo';

  @override
  String get pivaProfileAtecoLabel => 'Codice ATECO';

  @override
  String get pivaProfileAtecoNote =>
      'Il codice è letto come ATECO 2007. Il coefficiente resta modificabile.';

  @override
  String pivaProfileMinisterialGroup(String pct) {
    return 'Gruppo ministeriale: $pct%';
  }

  @override
  String get pivaProfileUseIt => 'Usalo';

  @override
  String get pivaProfileNoGroup =>
      'Nessun gruppo ministeriale per questo codice: inserisci il coefficiente a mano.';

  @override
  String get pivaProfileStartYearLabel => 'Aperta nel';

  @override
  String get pivaProfileStartupRate => 'Aliquota al 5%';

  @override
  String get pivaProfileFundLabel => 'Cassa previdenziale';

  @override
  String get pivaProfileFundNameLabel => 'Nome della cassa';

  @override
  String get pivaProfileOptional => 'Facoltativo';

  @override
  String get pivaProfileIntegrativoNote =>
      'Gli incassi si intendono comprensivi del contributo integrativo, che viene scorporato e mostrato come importo da riversare.';

  @override
  String get pivaProfileIncomeCategoriesLabel =>
      'Categorie che contano come incassi';

  @override
  String get pivaProfileNoIncomeCategories =>
      'Nessuna categoria di entrata: aggiungine una in Impostazioni.';

  @override
  String get pivaProfileSave => 'Salva profilo';

  @override
  String pivaProfileSaveError(String error) {
    return 'Errore nel salvataggio del profilo: $error';
  }

  @override
  String get pivaProfileSetUp => 'Imposta il profilo';

  @override
  String get pivaProfileErrAteco =>
      'Inserisci il codice ATECO con cifre e punti, come 62.01.00.';

  @override
  String get pivaProfileErrCoefficient =>
      'Inserisci il coefficiente di redditività come percentuale, fino a 100.';

  @override
  String get pivaProfileErrStartYear =>
      'Inserisci l\'anno di apertura della partita IVA.';

  @override
  String get pivaProfileErrFund => 'Scegli una cassa.';

  @override
  String get pivaProfileErrSubjective =>
      'Inserisci il contributo soggettivo come percentuale, fino a 100.';

  @override
  String get pivaProfileErrIntegrative =>
      'Inserisci il contributo integrativo come percentuale, fino a 100.';

  @override
  String get pivaProfileErrMinimums =>
      'Inserisci i contributi minimi come importi, ad esempio 1234,56.';

  @override
  String get pivaProfileErrCategories =>
      'Scegli almeno una categoria di entrata.';

  @override
  String get pivaDlTitle => 'Scadenze';

  @override
  String get pivaDlAdd => 'Aggiungi scadenza';

  @override
  String pivaDlCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scadenze',
      one: '1 scadenza',
    );
    return '$_temp0';
  }

  @override
  String get pivaDlOverdue => 'In ritardo';

  @override
  String get pivaDlNotRecorded => 'Non registrate';

  @override
  String get pivaDlNext => 'Prossima scadenza';

  @override
  String get pivaDlNothingUpcoming => 'niente in programma';

  @override
  String get pivaDlGroupUnrecorded => 'Passate, non registrate';

  @override
  String get pivaDlGroupPaid => 'Pagate';

  @override
  String pivaDlPaidOn(String date) {
    return 'Pagata il $date';
  }

  @override
  String get pivaDlNoDate => 'Senza data';

  @override
  String get pivaDlTypePassThrough =>
      'Integrativo · partita di giro, non deducibile';

  @override
  String get pivaDlMarkPaid => 'Segna pagata';

  @override
  String get pivaDlEmpty =>
      'Nessuna scadenza per ora. Compaiono quando il ledger ha entrate nelle categorie del profilo.';

  @override
  String get pivaDlNew => 'Nuova scadenza';

  @override
  String get pivaDlEdit => 'Modifica scadenza';

  @override
  String get pivaDlKind => 'Tipo';

  @override
  String get pivaDlLabel => 'Descrizione';

  @override
  String get pivaDlLabelHint => 'Rata rottamazione, bollo…';

  @override
  String get pivaDlDueOn => 'Scade il';

  @override
  String get pivaDlPickDate => 'Scegli una data';

  @override
  String get pivaDlNote => 'Nota';

  @override
  String get pivaDlPaid => 'Pagata';

  @override
  String get pivaDlPaidOnLabel => 'Pagata il';

  @override
  String get pivaDlErrAmount => 'Inserisci un importo, zero o più.';

  @override
  String get pivaDlErrDue => 'Scegli la data di scadenza.';

  @override
  String get pivaDlErrLabel => 'Scrivi di che scadenza si tratta.';

  @override
  String get pivaDlBackToEstimate => 'Torna alla stima';

  @override
  String get pivaDlRevertTitle => 'Tornare alla stima?';

  @override
  String pivaDlRevertBody(String label) {
    return 'L\'importo e il pagamento salvati per «$label» vengono rimossi e torna la stima.';
  }

  @override
  String get pivaDlDeleteTitle => 'Eliminare questa scadenza?';

  @override
  String pivaDlDeleteBody(String label) {
    return '«$label» viene tolta dal calendario.';
  }

  @override
  String pivaDlSaveError(String error) {
    return 'Scadenza non salvata. $error';
  }

  @override
  String pivaDlDeleteError(String error) {
    return 'Scadenza non rimossa. $error';
  }

  @override
  String pivaRemTitleDays(int days) {
    return 'Partita IVA · scade tra $days giorni';
  }

  @override
  String get pivaRemTitleTomorrow => 'Partita IVA · scade domani';

  @override
  String get pivaRemTitleToday => 'Partita IVA · scade oggi';

  @override
  String pivaRemBody(String label, String date, String amount) {
    return '$label · $date · $amount';
  }

  @override
  String pivaRemBodyEstimate(String label, String date, String amount) {
    return '$label · $date · circa $amount (stima)';
  }

  @override
  String get pivaRemSummary => 'Scadenze partita IVA';

  @override
  String get pivaRemSwitch => 'Scadenze partita IVA';

  @override
  String get pivaRemSwitchSubtitle =>
      '30, 7 e 1 giorno prima e il giorno stesso, alle 9:00';

  @override
  String get pivaRemNoProfile => 'Imposta prima il profilo partita IVA';

  @override
  String get pivaRemMasterOff => 'Attiva prima le notifiche push';

  @override
  String get pivaRemBlocked => 'Notifiche bloccate dal sistema';

  @override
  String pivaDeclBannerTitle(String year) {
    return 'Il registro non copre tutto il $year';
  }

  @override
  String pivaDeclBannerStart(String date, String year, String next) {
    return 'Comincia il $date. Il saldo $year e gli acconti $next si basano su quanto hai incassato quell\'anno.';
  }

  @override
  String pivaDeclBannerEmpty(String year, String next) {
    return 'Non ha ancora movimenti. Il saldo $year e gli acconti $next si basano su quanto hai incassato quell\'anno.';
  }

  @override
  String get pivaDeclared => 'dichiarato';

  @override
  String pivaDeclFieldLabel(String year) {
    return 'Incassato nel $year (€)';
  }

  @override
  String get pivaDeclFieldNote =>
      'Lordo, come incassato in banca. Vuoto: si legge dal registro.';

  @override
  String get pivaDeclFieldNoteCassa =>
      'Lordo, come incassato in banca, contributo integrativo compreso. Vuoto: si legge dal registro.';

  @override
  String pivaDeclFieldError(String year) {
    return 'Inserisci quanto hai incassato nel $year come importo, ad esempio 41600.';
  }

  @override
  String pivaDeclPrior(String year, String amount) {
    return '$year dichiarato: $amount';
  }

  @override
  String pivaDeclChartNote(String year, String gross, String total) {
    return 'Il $year è stato dichiarato come un unico importo annuo — $gross incassati, $total di compensi. Non ci sono mesi da disegnare.';
  }

  @override
  String pivaDeclChartPriorNote(String year) {
    return '$year: dichiarato come totale annuo, nessun mese da confrontare';
  }

  @override
  String pivaDeclChartSemantics(String year, String total) {
    return 'Compensi per mese nel $year, $total in totale';
  }

  @override
  String pivaDeclEstimateFoot(String year) {
    return 'I compensi $year vengono dalla cifra che hai dichiarato. Le cifre della commercialista sostituiscono la stima, scadenza per scadenza.';
  }

  @override
  String get pivaTabEstimate => 'Stima';

  @override
  String pivaNextLine(String date, String when) {
    return '$date, $when.';
  }

  @override
  String pivaWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fra $count giorni',
      one: 'domani',
      zero: 'oggi',
    );
    return '$_temp0';
  }

  @override
  String get pivaRulerToday => 'oggi';

  @override
  String pivaTileBy(String month) {
    return 'Entro $month';
  }

  @override
  String get pivaDlNone => 'niente';

  @override
  String pivaDlPastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passate',
      one: '1 passata',
    );
    return '$_temp0';
  }

  @override
  String pivaThenIn(String year) {
    return 'Poi, nel $year';
  }

  @override
  String pivaItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get pivaKindEstimate => 'stima';

  @override
  String get pivaKindOfficial => 'ufficiale';

  @override
  String get pivaAllDeadlines => 'Tutte le scadenze';

  @override
  String get pivaDlGroupDue => 'Da versare';

  @override
  String get pivaDlPassThrough => 'partita di giro';

  @override
  String get pivaDlMarkedPaid => 'Segnata come pagata.';

  @override
  String pivaPctUp(int percent, String year, String article, String same) {
    String _temp0 = intl.Intl.selectLogic(article, {
      'yes': 'L\'',
      'other': 'Il ',
    });
    String _temp1 = intl.Intl.selectLogic(same, {
      'yes': ', alla stessa data',
      'other': '',
    });
    return '$_temp0$percent% in più del $year$_temp1.';
  }

  @override
  String pivaPctDown(int percent, String year, String article, String same) {
    String _temp0 = intl.Intl.selectLogic(article, {
      'yes': 'L\'',
      'other': 'Il ',
    });
    String _temp1 = intl.Intl.selectLogic(same, {
      'yes': ', alla stessa data',
      'other': '',
    });
    return '$_temp0$percent% in meno del $year$_temp1.';
  }

  @override
  String pivaPctFlat(String year, String same) {
    String _temp0 = intl.Intl.selectLogic(same, {
      'yes': ', alla stessa data',
      'other': '',
    });
    return 'Come il $year$_temp0.';
  }

  @override
  String pivaPctNew(String year) {
    return 'Nuovo: nel $year non c\'erano incassi.';
  }

  @override
  String get pivaLimitTitle => 'Limite del forfettario';

  @override
  String pivaLimitLeft(String amount) {
    return 'mancano $amount';
  }

  @override
  String pivaLimitOver(String amount) {
    return '$amount oltre il limite';
  }

  @override
  String pivaLimitNote(String limit, String exit) {
    return 'Oltre $limit esci dal regime dall\'anno dopo, oltre $exit subito.';
  }

  @override
  String pivaNetEstimated(String year) {
    return 'Netto stimato $year';
  }

  @override
  String pivaNetProvisional(String year) {
    return 'Netto stimato $year, provvisorio';
  }

  @override
  String pivaKeepPct(int percent, String article) {
    String _temp0 = intl.Intl.selectLogic(article, {
      'yes': 'L\'',
      'other': 'Il ',
    });
    return '$_temp0$percent% dei compensi resta a te.';
  }

  @override
  String get pivaStay => 'Ti resta';

  @override
  String get pivaStepTitle => 'L\'imposta, passo per passo';

  @override
  String get pivaDeclBannerLabel => 'Manca un dato';

  @override
  String pivaDeclWrite(String year) {
    return 'Scrivi l\'incasso del $year';
  }

  @override
  String pivaDeclUseLedger(String amount) {
    return 'Usa il registro, $amount';
  }

  @override
  String get pivaEmptyTitle => 'Sei in regime forfettario?';

  @override
  String get importSelectWalletError => 'Seleziona un conto';

  @override
  String importSuccess(int count) {
    return 'Movimenti importati: $count';
  }

  @override
  String importError(String error) {
    return 'Errore durante l\'importazione: $error';
  }

  @override
  String get importSelectWalletTitle => 'Seleziona conto';

  @override
  String get importPreviewTitle => 'Anteprima importazione';

  @override
  String get importToWallet => 'Importa nel conto';

  @override
  String get importConfirm => 'Conferma importazione';

  @override
  String get importFoundLabel => 'Trovate nel file';

  @override
  String importCaptionQif(String total) {
    return 'Totale $total. Scorri una riga per toglierla.';
  }

  @override
  String importCaptionStatement(String total) {
    return 'Totale $total. Le nuove finiscono in Da rivedere.';
  }

  @override
  String get chartNoDataYear => 'Nessun dato disponibile per quest\'anno';

  @override
  String chartWeekShort(int week) {
    return 'S$week';
  }

  @override
  String get uiSelectCategory => 'Seleziona categoria';

  @override
  String get uiNoCategories => 'Nessuna categoria trovata';

  @override
  String get uiSelectWallet => 'Seleziona conto';

  @override
  String get uiAllWallets => 'Tutti i conti';

  @override
  String get notifBackupDone => 'Backup automatico completato.';

  @override
  String get notifBackupFailed =>
      'Backup automatico non riuscito. Controlla le impostazioni.';

  @override
  String get notifBudgetAlertTitle => 'Avviso budget';

  @override
  String notifBudgetReached(String category) {
    return 'Hai raggiunto il budget per $category!';
  }

  @override
  String notifBudgetUsedPct(String percent, String category) {
    return 'Hai utilizzato il $percent% del budget per $category.';
  }

  @override
  String get notifDailyTitle => 'Registra le spese';

  @override
  String get notifDailyBody =>
      'Non dimenticare di registrare le spese di oggi!';

  @override
  String get notifBackupProgressTitle => 'Backup in corso...';

  @override
  String get notifBackupSuccessTitle => 'Backup riuscito';

  @override
  String get notifBackupFailedTitle => 'Backup non riuscito';

  @override
  String get notifBackupProgressBody => 'Salvataggio dei dati in corso.';

  @override
  String get notifBackupSuccessBody => 'I tuoi dati sono stati salvati.';

  @override
  String get notifBackupErrorBody =>
      'Si è verificato un errore durante il backup.';

  @override
  String get notifEmailIncome => 'Accredito da rivedere';

  @override
  String get notifBankDraftsSummary => 'Movimenti da rivedere';

  @override
  String get notifEmailReview => 'Bonifico da rivedere';

  @override
  String get notifEmailExpense => 'Pagamento da rivedere';

  @override
  String get setSettings => 'Impostazioni';

  @override
  String get setAccount => 'Account';

  @override
  String get setProfile => 'Profilo';

  @override
  String get setAppearance => 'Aspetto';

  @override
  String get setAppearanceSubtitle => 'Tema e lingua';

  @override
  String get setPreferences => 'Preferenze';

  @override
  String get setPreferencesSubtitle => 'Valuta, notifiche';

  @override
  String get setIntegrationsBackup => 'Integrazioni e backup';

  @override
  String get setIntegrationsBackupSubtitle => 'Server, banca, backup';

  @override
  String get setData => 'Dati';

  @override
  String get setAbout => 'Informazioni';

  @override
  String get setSourceCode => 'Codice sorgente';

  @override
  String get setSignOut => 'Esci';

  @override
  String get setImportQuicken => 'Importa da Quicken';

  @override
  String get setImportQuickenSubtitle => 'Un file .qif';

  @override
  String get setSelectQifFile => 'Seleziona un file .qif';

  @override
  String get setLanguage => 'Lingua';

  @override
  String get setBrightness => 'Luminosità';

  @override
  String get setPreview => 'Anteprima';

  @override
  String setPreviewFree(String month) {
    return 'liberi a $month';
  }

  @override
  String get setThemeLight => 'Chiaro';

  @override
  String get setThemeDark => 'Scuro';

  @override
  String get setAmoledBlack => 'Nero AMOLED';

  @override
  String get setAmoledBlackSubtitle => 'Sfondo nero puro in modalità scura';

  @override
  String get setCategories => 'Categorie';

  @override
  String get setTags => 'Tag';

  @override
  String get setWallets => 'Conti';

  @override
  String get setNoCategories => 'Ancora nessuna categoria';

  @override
  String get setCreateFirstCategory => 'Crea la tua prima categoria';

  @override
  String get setNoTags => 'Ancora nessun tag';

  @override
  String get setNoWallets => 'Ancora nessun conto';

  @override
  String get setExpenses => 'Spese';

  @override
  String get setIncome => 'Entrate';

  @override
  String get setRestoreDefaults => 'Ripristina predefiniti';

  @override
  String get setRestoreDefaultsTitle => 'Ripristinare i predefiniti?';

  @override
  String get setRestoreCategoriesBody =>
      'Riporta le categorie predefinite che hai eliminato. Quelle rinominate e le tue categorie personalizzate restano come sono.';

  @override
  String get setRestoreTagsBody =>
      'Riporta i tag predefiniti che hai eliminato. Quelli rinominati e i tuoi tag personalizzati restano come sono.';

  @override
  String get setRestore => 'Ripristina';

  @override
  String get setRestoreConfirmTitle => 'Sostituire i dati del telefono?';

  @override
  String get setRestoreConfirmBody =>
      'Il backup sostituisce tutto ciò che è salvato su questo telefono. Non si può annullare.';

  @override
  String get setCategoriesRestored => 'Categorie predefinite ripristinate';

  @override
  String get setTagsRestored => 'Tag predefiniti ripristinati';

  @override
  String get setNothingToRestore => 'Niente da ripristinare';

  @override
  String get setDeleteCategoryTitle => 'Eliminare la categoria?';

  @override
  String get setDeleteTagTitle => 'Eliminare il tag?';

  @override
  String get setDeleteWalletTitle => 'Eliminare il conto?';

  @override
  String setDeleteConfirmBody(String name) {
    return 'Eliminare \'$name\'?';
  }

  @override
  String setDeleteWalletBody(String name) {
    return 'Eliminare \'$name\'? I movimenti non verranno eliminati ma potrebbero restare senza conto.';
  }

  @override
  String setErrorWithDetails(String error) {
    return 'Errore: $error';
  }

  @override
  String get setNewCategory => 'Nuova categoria';

  @override
  String get setEditCategory => 'Modifica categoria';

  @override
  String get setFieldName => 'Nome';

  @override
  String get setFieldDescription => 'Descrizione (opzionale)';

  @override
  String get setIconGroupCommon => 'Più comuni';

  @override
  String get setIconGroupFoodDrink => 'Cibo e bevande';

  @override
  String get setIconGroupTransport => 'Trasporti';

  @override
  String get setIconGroupShopping => 'Shopping';

  @override
  String get setIconGroupEntertainment => 'Intrattenimento';

  @override
  String get setIconGroupHealthPersonal => 'Salute e benessere';

  @override
  String get setIconGroupHomeUtilities => 'Casa e utenze';

  @override
  String get setIconGroupWorkFinance => 'Lavoro e finanza';

  @override
  String get setIconGroupTravel => 'Viaggi';

  @override
  String get setSaveCategory => 'Salva categoria';

  @override
  String get setNewTag => 'Nuovo tag';

  @override
  String get setEditTag => 'Modifica tag';

  @override
  String get setTagName => 'Nome tag';

  @override
  String get setCreateTag => 'Crea tag';

  @override
  String get setUpdateTag => 'Aggiorna tag';

  @override
  String get setNewWallet => 'Nuovo conto';

  @override
  String get setEditWallet => 'Modifica conto';

  @override
  String get setInitialAmount => 'Importo iniziale';

  @override
  String get setStartingDate => 'Data di inizio';

  @override
  String get setAllTransactions => 'Tutti i movimenti';

  @override
  String get setSetAsDefault => 'Imposta come predefinito';

  @override
  String setWalletSince(String date) {
    return 'Dal $date';
  }

  @override
  String get setGeneral => 'Generali';

  @override
  String get setCurrency => 'Valuta';

  @override
  String get setSelectCurrency => 'Seleziona valuta';

  @override
  String get setCurrencyEur => 'Euro';

  @override
  String get setCurrencyUsd => 'Dollaro USA';

  @override
  String get setCurrencyGbp => 'Sterlina britannica';

  @override
  String get setCurrencyJpy => 'Yen giapponese';

  @override
  String get setNotifications => 'Notifiche';

  @override
  String get setFixPermissions => 'Correggi permessi';

  @override
  String get setFixPermissionsSubtitle => 'Tocca per attivare le notifiche';

  @override
  String get setProfileAccount => 'Account';

  @override
  String get setChangePicture => 'Cambia foto';

  @override
  String get setNotifBlockedTitle => 'Il telefono le blocca';

  @override
  String get setNotifBlockedBody =>
      'Nessun avviso arriva finché non dai il permesso.';

  @override
  String get setNotifOnTitle => 'Attive';

  @override
  String get setNotifOnBody => 'Gli avvisi arrivano sul telefono.';

  @override
  String get setNotifOffTitle => 'Disattivate';

  @override
  String get setNotifOffBody => 'Nessun avviso arriva finché non le accendi.';

  @override
  String get setSourceCodeSubtitle => 'Si apre su GitHub';

  @override
  String get setPivaNotSet => 'Da impostare';

  @override
  String get setPushNotifications => 'Notifiche push';

  @override
  String get setPushNotificationsSubtitle => 'Avvisi principali di sistema';

  @override
  String get setBudgetAlerts => 'Avvisi budget';

  @override
  String get setBudgetAlertsSubtitle => 'Soglie limite';

  @override
  String get setDailyReminder => 'Promemoria giornaliero';

  @override
  String get setDailyReminderSubtitle => 'Registrazione manuale';

  @override
  String get setReminderTime => 'Orario promemoria';

  @override
  String get setIntegrations => 'Integrazioni';

  @override
  String get setServer => 'Server';

  @override
  String get setNotConfigured => 'Non configurato';

  @override
  String get setSyncNow => 'Sincronizza ora';

  @override
  String get setPushEverything => 'Invia tutto';

  @override
  String get setPullEverything => 'Scarica tutto';

  @override
  String get setConfigureServerFirst => 'Configura prima l\'URL del server';

  @override
  String setSyncFailed(String error) {
    return 'Sincronizzazione non riuscita: $error';
  }

  @override
  String get setPbHost => 'Host o IP';

  @override
  String get setPbPort => 'Porta';

  @override
  String get setConnectDrive => 'Connetti Google Drive';

  @override
  String get setConnectDriveSubtitle => 'Backup e ripristino dal cloud';

  @override
  String get setDriveConnected => 'Drive connesso';

  @override
  String get setGoogleConnected => 'Connesso a Google';

  @override
  String setSignInFailed(String error) {
    return 'Accesso non riuscito: $error';
  }

  @override
  String get setSignInCancelled => 'Accesso annullato';

  @override
  String get setBackupDone => 'Backup riuscito';

  @override
  String setBackupFailed(String error) {
    return 'Backup non riuscito: $error';
  }

  @override
  String get setNoBackups => 'Nessun backup trovato';

  @override
  String get setSelectBackup => 'Seleziona backup';

  @override
  String get setUnknown => 'Sconosciuto';

  @override
  String get setRestoreDone => 'Ripristino riuscito';

  @override
  String setRestoreFailed(String error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String get setSpreadsheet => 'Foglio di calcolo';

  @override
  String get setSheetsConfig => 'Configurazione Google Sheets';

  @override
  String get setSpreadsheetId => 'ID foglio di calcolo';

  @override
  String get setSpreadsheetIdHint => 'Dall\'URL del foglio Google';

  @override
  String get setSheetName => 'Nome del foglio';

  @override
  String get setSheetNameHint => 'es. Spese';

  @override
  String get setNeverSynced => 'Mai sincronizzato';

  @override
  String get setSearchWindow => 'Finestra di ricerca';

  @override
  String setDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get setCustom => 'Personalizzato…';

  @override
  String get setDaysToScan => 'Giorni da scansionare';

  @override
  String get setDaysUnit => 'giorni';

  @override
  String setNewDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi movimenti da rivedere',
      one: '1 nuovo movimento da rivedere',
    );
    return '$_temp0';
  }

  @override
  String setUnreadEmails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count email non riconosciute',
      one: '1 email non riconosciuta',
    );
    return '$_temp0';
  }

  @override
  String get setNoNewTransactions => 'Nessun nuovo movimento';

  @override
  String setEmailSyncFailed(String error) {
    return 'Sincronizzazione email fallita: $error';
  }

  @override
  String get setNotificationAccess => 'Accesso alle notifiche';

  @override
  String get setNotificationAccessBody =>
      'Per leggere le notifiche di Revolut e PayPal, Budgetti ha bisogno dell\'accesso alle notifiche di sistema. Aprire le impostazioni?';

  @override
  String get setLater => 'Più tardi';

  @override
  String get setOpenSettings => 'Apri impostazioni';

  @override
  String setUnreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifiche non riconosciute',
      one: '1 notifica non riconosciuta',
    );
    return '$_temp0';
  }

  @override
  String get setNoNewNotifications => 'Nessuna nuova notifica';

  @override
  String get setNotificationAccessMissing =>
      'Accesso alle notifiche non concesso';

  @override
  String setNotificationReadFailed(String error) {
    return 'Lettura notifiche fallita: $error';
  }

  @override
  String setCountToReview(int count) {
    return '$count da rivedere';
  }

  @override
  String setCountAlreadyPresent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count già presenti',
      one: '1 già presente',
    );
    return '$_temp0';
  }

  @override
  String setCountUnreadableRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe illeggibili',
      one: '1 riga illeggibile',
    );
    return '$_temp0';
  }

  @override
  String get setNoTransactionsInFile => 'Nessun movimento trovato nel file';

  @override
  String get setReview => 'Rivedi';

  @override
  String setStatementImportFailed(String error) {
    return 'Import estratto conto fallito: $error';
  }

  @override
  String get setAutoBackupToggle => 'Backup automatico';

  @override
  String get setLastBackup => 'Ultimo backup';

  @override
  String get setNeverBackedUp => 'Nessun backup finora';

  @override
  String get setExportBackup => 'Esporta backup (JSON)';

  @override
  String get setImportBackup => 'Importa backup (JSON)';

  @override
  String get statsTitle => 'Statistiche';

  @override
  String statsError(String err) {
    return 'Errore: $err';
  }

  @override
  String get statsTrends => 'Andamento';

  @override
  String get statsCategories => 'Categorie';

  @override
  String get statsNoTagsHint => 'Nessuna spesa con tag in questo periodo.';

  @override
  String get statsTransactions => 'Movimenti';

  @override
  String statsNoTransactionsIn(String label) {
    return 'Nessun movimento in $label.';
  }

  @override
  String get statsScopeExpenses => 'Spese';

  @override
  String get statsScopeIncome => 'Entrate';

  @override
  String get statsMonth => 'Mese';

  @override
  String get statsYear => 'Anno';

  @override
  String get statsPredicted => 'Previsto';

  @override
  String get txAllTime => 'Sempre';

  @override
  String get txAllWallets => 'Tutti i conti';

  @override
  String get txAlreadyInAccount => 'Già nel conto';

  @override
  String get txApprove => 'Approva';

  @override
  String get txBetweenYourWallets => 'Giroconto tra i tuoi conti';

  @override
  String get txCategories => 'Categorie';

  @override
  String get txCredit => 'Accredito';

  @override
  String get txDateRange => 'Periodo';

  @override
  String get txDetails => 'Dettagli';

  @override
  String get txDestinationWallet => 'Conto di destinazione';

  @override
  String get txEditExpense => 'Modifica spesa';

  @override
  String get txEditIncome => 'Modifica entrata';

  @override
  String get txEditTransfer => 'Modifica giroconto';

  @override
  String get txEmail => 'Email';

  @override
  String get txEnterAmount => 'Inserisci l\'importo';

  @override
  String get txEnterDescription => 'Inserisci una descrizione';

  @override
  String get txEditAndApprove => 'Modifica e approva';

  @override
  String txError(String error) {
    return 'Errore: $error';
  }

  @override
  String txErrorLoadingAccounts(String error) {
    return 'Errore nel caricamento dei conti: $error';
  }

  @override
  String txErrorLoadingCategories(String error) {
    return 'Errore nel caricamento delle categorie: $error';
  }

  @override
  String txErrorLoadingTags(String error) {
    return 'Errore nel caricamento dei tag: $error';
  }

  @override
  String get txExternalOutflow => 'Uscita verso esterno';

  @override
  String get txFilterByWallet => 'Filtra per conto';

  @override
  String get txFilters => 'Filtri';

  @override
  String get txFrom => 'Da';

  @override
  String get txFromEmail => 'Dal messaggio';

  @override
  String get txIgnore => 'Ignora';

  @override
  String get txInstallment => 'Rata';

  @override
  String txInstallmentOption(String amount, int count, int paid) {
    return '$amount × $count · $paid pagate finora';
  }

  @override
  String get txShared => 'Condivisa';

  @override
  String get txSharedOthersOwe => 'Condivisa — gli altri devono';

  @override
  String get txNotShared => 'Non condivisa';

  @override
  String txOthersOwe(String amount) {
    return 'gli altri devono $amount';
  }

  @override
  String get txSplitIn => 'Dividi in';

  @override
  String get txOfWhichIOffer => 'Di cui offro';

  @override
  String get txAllAdvanced => 'Tutto anticipato';

  @override
  String get txEnterAmountFirst => 'Inserisci prima l\'importo.';

  @override
  String get txShareInvalid =>
      'Inserisci quanto devono gli altri come importo, o lascia vuoto.';

  @override
  String get txShareTooMuch =>
      'Gli altri non possono dovere più dell\'intera spesa.';

  @override
  String get txPaysBack => 'Rimborsa';

  @override
  String get txNotAReimbursement => 'Non è un rimborso';

  @override
  String get txLinkedMissing => 'Collegato a una spesa che non c\'è';

  @override
  String get txReimbursements => 'Rimborsi';

  @override
  String get txAttachReimbursement => 'Collega un rimborso';

  @override
  String get txAttach => 'Collega';

  @override
  String get txUnlink => 'Scollega';

  @override
  String get txNoUnlinkedIncomes => 'Nessuna entrata da collegare.';

  @override
  String txToReceive(String owed) {
    return '$owed da ricevere';
  }

  @override
  String txToReceiveReceived(String owed, String received) {
    return '$owed dovuti · $received ricevuti';
  }

  @override
  String get txSettled => 'saldata';

  @override
  String txReimbursementSurplus(String amount) {
    return '+$amount di rimborso in eccesso';
  }

  @override
  String get txGiveUpRest => 'Rinuncia al resto';

  @override
  String get txGiveUpRestTitle => 'Rinunciare al resto?';

  @override
  String txGiveUpRestBody(String amount, String title) {
    return '$amount non tornerà: diventa parte della tua quota di $title.';
  }

  @override
  String get txGiveUp => 'Rinuncia';

  @override
  String get txPaysBackMarker => 'rimborso';

  @override
  String get txPaysBackMissing => 'rimborso · spesa mancante';

  @override
  String txDueShort(String amount) {
    return '$amount dovuti';
  }

  @override
  String txMoreShort(String amount) {
    return '+$amount in eccesso';
  }

  @override
  String get txPaysBackShort => '← rimborso';

  @override
  String get txPaysBackMissingShort => '← mancante';

  @override
  String get txInvalidAmount => 'Non valido';

  @override
  String get txIsSameExpense => 'È la stessa spesa?';

  @override
  String get txMovements => 'Movimenti';

  @override
  String get txMovementUndecided => 'Movimento — da decidere';

  @override
  String get txNewExpense => 'Nuova spesa';

  @override
  String get txNewIncome => 'Nuova entrata';

  @override
  String get txNewTransfer => 'Nuovo giroconto';

  @override
  String get txNoContent => '(nessun contenuto)';

  @override
  String get txNoDifferent => 'No, è diversa';

  @override
  String get txNoResults => 'Nessun risultato';

  @override
  String get txNoResultsHint =>
      'Prova un\'altra parola, o allarga filtri e periodo';

  @override
  String get txNoTransactionsPeriod => 'Nessun movimento in questo periodo';

  @override
  String get txNoTransactionsToReview => 'Nessun movimento da rivedere';

  @override
  String get txNoWalletSelected => 'Nessun conto selezionato';

  @override
  String get txNotARate => 'Non è una rata';

  @override
  String get txNote => 'Nota';

  @override
  String get txNoteHint => 'Per cosa era?';

  @override
  String get txNotification => 'Notifica';

  @override
  String get txNowLooksDuplicate =>
      'Sembra un doppione di un movimento già registrato — controlla';

  @override
  String txOcrError(String error) {
    return 'Errore OCR: $error';
  }

  @override
  String get txPayment => 'Pagamento';

  @override
  String get txPossiblyAlreadyRecorded => 'Forse già registrata';

  @override
  String get txPleaseSelectOtherWallet =>
      'Seleziona un conto di destinazione diverso';

  @override
  String get txPleaseSelectWallet => 'Seleziona un conto';

  @override
  String get txReceiptScanned => 'Ricevuta scansionata';

  @override
  String get txResetAll => 'Azzera tutto';

  @override
  String txReviewBannerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti da rivedere',
      one: '1 movimento da rivedere',
    );
    return '$_temp0';
  }

  @override
  String get txReviewInbox => 'Da rivedere';

  @override
  String get txScan => 'Scansiona';

  @override
  String get txSelect => 'Seleziona';

  @override
  String get txSelectCategory => 'Seleziona categoria';

  @override
  String get txSelectDestination => 'Seleziona destinazione';

  @override
  String get txSelectFromAccount => 'Seleziona conto di origine';

  @override
  String get txSelectFromWallet => 'Seleziona conto di origine';

  @override
  String get txSelectSource => 'Seleziona origine';

  @override
  String get txSelectToAccount => 'Seleziona conto di destinazione';

  @override
  String get txSelectToWallet => 'Seleziona conto di destinazione';

  @override
  String get txSelectWallet => 'Seleziona conto';

  @override
  String get txSearch => 'Cerca';

  @override
  String get txSearchClear => 'Cancella';

  @override
  String get txClearSelection => 'Annulla selezione';

  @override
  String get txSelectAll => 'Seleziona tutto';

  @override
  String get txDeselectAll => 'Deseleziona tutto';

  @override
  String get txSepaUndecided => 'Bonifico SEPA — da decidere';

  @override
  String get txSourceWallet => 'Conto di origine';

  @override
  String get txSwipeNext => 'Scorri per il movimento successivo';

  @override
  String get txTo => 'A';

  @override
  String get txTransferDetails => 'Dettagli giroconto';

  @override
  String get txTransactionAdded => 'Movimento aggiunto';

  @override
  String get txTransactionUpdated => 'Movimento aggiornato';

  @override
  String txUnrecognizedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messaggi non riconosciuti',
      one: '1 messaggio non riconosciuto',
    );
    return '$_temp0';
  }

  @override
  String get txUnrecognizedMessages => 'Messaggi non riconosciuti';

  @override
  String txUnreadableMessage(String kind, String source, String date) {
    return '$kind $source del $date — non sono riuscito a leggerla';
  }

  @override
  String get txTitleLabel => 'Titolo';

  @override
  String get txUpdate => 'Aggiorna';

  @override
  String get txWhatKindOfTransfer => 'Che tipo di bonifico è?';

  @override
  String get txYesSame => 'Sì, è la stessa';

  @override
  String get txYouReceived => 'Hai ricevuto';

  @override
  String get txYouSpent => 'Hai speso';

  @override
  String get txYouTransferred => 'Hai trasferito';

  @override
  String get errNetwork =>
      'Server irraggiungibile. Controlla la connessione e riprova.';

  @override
  String errServer(int code) {
    return 'Il server ha rifiutato la richiesta (codice $code).';
  }

  @override
  String get errUnexpected => 'Qualcosa è andato storto. Riprova.';

  @override
  String get commonDiscardTitle => 'Scartare le modifiche?';

  @override
  String get commonDiscardBody =>
      'Quello che hai scritto qui non è stato salvato.';

  @override
  String get commonDiscard => 'Scarta';

  @override
  String get commonKeepEditing => 'Continua a modificare';

  @override
  String homeBalanceOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saldo su $count conti',
      one: 'Saldo su 1 conto',
    );
    return '$_temp0';
  }

  @override
  String homeBudgetOf(String month) {
    return 'Budget di $month';
  }

  @override
  String homeBudgetFree(String amount) {
    return '$amount liberi';
  }

  @override
  String homeBudgetOver(String amount) {
    return '$amount oltre il budget';
  }

  @override
  String get homeToday => 'oggi';

  @override
  String homeBudgetAhead(String spent, String limit, String ahead) {
    return 'Spesi $spent di $limit, $ahead oltre il ritmo.';
  }

  @override
  String homeBudgetUnder(String spent, String limit) {
    return 'Spesi $spent di $limit, sotto il ritmo.';
  }

  @override
  String homeKeyNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi',
      one: '1 nuovo',
    );
    return '$_temp0';
  }

  @override
  String get homeNothing => 'niente';

  @override
  String homeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'fra $days giorni',
      one: 'domani',
      zero: 'oggi',
    );
    return '$_temp0';
  }

  @override
  String get homeOverdue => 'scaduta';

  @override
  String homeRunning(int count) {
    return '$count in corso';
  }

  @override
  String get homeComingUp => 'In arrivo';

  @override
  String homeRateOf(int n, int total) {
    return 'Rata $n di $total';
  }

  @override
  String homeRateTitle(String name) {
    return 'Rata $name';
  }

  @override
  String get homeKeyRates => 'Rate';

  @override
  String movNetOf(String month, String income, String expense) {
    return 'Netto di $month. Entrate $income, uscite $expense.';
  }

  @override
  String movNetPeriod(String income, String expense) {
    return 'Netto del periodo. Entrate $income, uscite $expense.';
  }

  @override
  String movNoneIn(String month) {
    return 'Nessun movimento a $month.';
  }

  @override
  String movFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti trovati.',
      one: '1 movimento trovato.',
      zero: 'Nessun movimento trovato.',
    );
    return '$_temp0';
  }

  @override
  String movFoundAverage(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti trovati',
      one: '1 movimento trovato',
    );
    return '$_temp0, in media $average a spesa.';
  }

  @override
  String get movEmptyTitle => 'Niente in questo periodo';

  @override
  String get movEmptyBody =>
      'Aggiungi un movimento, o allarga il periodo dai filtri.';

  @override
  String get movEmptyAction => 'Aggiungi un movimento';

  @override
  String get movToday => 'Oggi';

  @override
  String get movYesterday => 'Ieri';

  @override
  String movOwnShare(String amount) {
    return 'tua parte $amount';
  }

  @override
  String get movPresetThisMonth => 'Questo mese';

  @override
  String get movPresetLast7 => '7 giorni';

  @override
  String get movPresetLast30 => '30 giorni';

  @override
  String get movPresetThisYear => 'Quest\'anno';

  @override
  String get movPresetPick => 'Scegli date';

  @override
  String movShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count movimenti',
      one: 'Mostra 1 movimento',
      zero: 'Nessun movimento',
    );
    return '$_temp0';
  }

  @override
  String movSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String movDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count movimenti?',
      one: 'Eliminare 1 movimento?',
    );
    return '$_temp0';
  }

  @override
  String movDeleteBody(String names, String total) {
    return '$names, $total in tutto. Non si può annullare.';
  }

  @override
  String movNamesJoin(String list, String last) {
    return '$list e $last';
  }

  @override
  String movNamesMore(String list, int count) {
    return '$list e altri $count';
  }

  @override
  String get addDescription => 'Descrizione';

  @override
  String get addSplit => 'Dividi';

  @override
  String get addSplitNo => 'No';

  @override
  String get addBackspace => 'Cancella l\'ultima cifra';

  @override
  String addTypicalSpend(String name, String amount) {
    return 'Da $name spendi in media $amount a volta.';
  }

  @override
  String get addHowMany => 'In quanti';

  @override
  String addPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'persone',
      one: 'persona',
    );
    return '$_temp0';
  }

  @override
  String get addOffered => 'Di cui offro';

  @override
  String get addOfferedLess => 'Uno in meno';

  @override
  String get addOfferedMore => 'Uno in più';

  @override
  String get addAllAdvanced => 'Ho anticipato tutto';

  @override
  String get addDone => 'Fatto';

  @override
  String addSplitIn(int count) {
    return 'In $count';
  }

  @override
  String get addSplitAll => 'Tutto';

  @override
  String addSplitSentence(String others, String own) {
    return 'Gli altri ti devono $others. Nei tuoi conti entra solo la tua parte, $own.';
  }

  @override
  String addDateMoved(String when) {
    return 'Spostata a $when. Scorrendo più veloce salta di una settimana.';
  }

  @override
  String get addReimburses => 'Restituisce';

  @override
  String addReimbursesNote(String title) {
    return 'Non conta come entrata: chiude quello che ti dovevano per $title.';
  }

  @override
  String get addReimbursesMissing =>
      'Non conta come entrata: la spesa che chiude non c\'è più.';

  @override
  String get detShared => 'Spesa condivisa';

  @override
  String get detNotIncome => 'Un rimborso non conta come entrata.';

  @override
  String get detYours => 'Tua parte';

  @override
  String get detReceived => 'Ricevuti';

  @override
  String get detMissing => 'Mancano';

  @override
  String get detBecomes => 'Diventa';

  @override
  String detBalance(String amount) {
    return 'saldo $amount';
  }

  @override
  String detOthers(String amount) {
    return 'Altri $amount';
  }

  @override
  String get detNotInstallment => 'Non è una rata';

  @override
  String detPlanTitle(String name) {
    return 'Piano $name';
  }

  @override
  String detPlanFigures(int count, String amount) {
    return '$count da $amount';
  }

  @override
  String detPlanProgress(int paid, int count, int linked) {
    return '$paid di $count pagate, $linked collegate a un movimento.';
  }

  @override
  String get detOpenPlan => 'Apri il piano';

  @override
  String get detReimbursements => 'Rimborsi';

  @override
  String get detLinkTitle => 'Collega un rimborso';

  @override
  String detLinkBody(String amount) {
    return 'Mancano $amount. Sono le entrate non ancora collegate.';
  }

  @override
  String get detLinkNone => 'Nessuna entrata libera da collegare.';

  @override
  String get detLinked => 'Rimborso collegato';

  @override
  String get detUnlinked => 'Rimborso scollegato';

  @override
  String get detUndo => 'Annulla';

  @override
  String detRepaidOf(String date, String received, String owed) {
    return '$date, ricevuti $received di $owed';
  }

  @override
  String get detTransferNote =>
      'Un giroconto tra i tuoi conti: non conta né tra le spese né tra le entrate.';

  @override
  String get detSwap => 'Inverti i conti';

  @override
  String get detEdit => 'Modifica';

  @override
  String get detAmount => 'Importo';

  @override
  String get detNoPlans => 'Nessun piano a rate. Aggiungine uno da Home, Rate.';

  @override
  String detPosition(int n, int m) {
    return '$n di $m';
  }

  @override
  String detSplitOffer(int count, int offered) {
    return 'In $count, offri $offered';
  }

  @override
  String get detYourShare => 'La tua parte';

  @override
  String get detLinkBodyDone => 'Sono le entrate non ancora collegate.';

  @override
  String get revOneByOne => 'Una alla volta';

  @override
  String get revList => 'Elenco';

  @override
  String get revShowList => 'Mostra l\'elenco';

  @override
  String get revShowCards => 'Mostra una alla volta';

  @override
  String revPosition(int n, int total) {
    return '$n di $total';
  }

  @override
  String revFromToday(String source, String time) {
    return '$source, oggi alle $time';
  }

  @override
  String revFromDay(String source, String day) {
    return '$source, $day';
  }

  @override
  String revRowToday(String source) {
    return '$source, oggi';
  }

  @override
  String revRowYesterday(String source) {
    return '$source, ieri';
  }

  @override
  String get revCategorySuggested => 'Categoria, suggerita';

  @override
  String get revNoCategory => 'Nessuna';

  @override
  String get revPickAccount => 'Scegli il conto su cui registrarla.';

  @override
  String get revDuplicateCaption =>
      'Forse è già nel conto. Il pallino segna cosa è diverso.';

  @override
  String get revFieldName => 'Nome';

  @override
  String get revFieldAmount => 'Importo';

  @override
  String get revSameNote =>
      '«Sì» scarta la bozza e tiene il movimento che hai già.';

  @override
  String get revUnreadFigure => 'Non l\'ho capita';

  @override
  String get revUnreadNotification => 'Notifica senza importo leggibile';

  @override
  String get revUnreadEmail => 'Email senza importo leggibile';

  @override
  String get revUnreadCaption =>
      'Resta qui finché non decidi tu: niente va perso.';

  @override
  String get revRawText => 'Testo ricevuto';

  @override
  String get revCopy => 'Copia';

  @override
  String get revCopied => 'Testo copiato';

  @override
  String get revFillByHand => 'Compila a mano';

  @override
  String get revKindCaption =>
      'Il messaggio non dice se i soldi sono usciti o solo spostati.';

  @override
  String get revAnExpense => 'Una spesa';

  @override
  String get revMoneyOut => 'Soldi usciti';

  @override
  String get revATransfer => 'Un giroconto';

  @override
  String get revBetweenYours => 'Tra i tuoi conti';

  @override
  String get revToWhich => 'Verso quale conto';

  @override
  String get revApproveTransfer => 'Approva giroconto';

  @override
  String revForeignCaption(String original) {
    return 'Sono $original al cambio BCE di oggi. Correggi se l’addebito è diverso.';
  }

  @override
  String revForeignNoRate(String original) {
    return 'Scrivi l’importo in euro. L’originale è $original.';
  }

  @override
  String get revForeignNeedAmount => 'Serve l’importo in euro.';

  @override
  String get revRowKind => 'Spesa o giroconto?';

  @override
  String get revRowForeign => 'Importo in euro da confermare';

  @override
  String get revRowUnreadable => 'Non sono riuscito a leggerla';

  @override
  String revRowNotification(String source) {
    return 'Notifica $source';
  }

  @override
  String revRowEmail(String source) {
    return 'Email $source';
  }

  @override
  String revApproveReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approva le $count pronte',
      one: 'Approva la pronta',
    );
    return '$_temp0';
  }

  @override
  String revApproveRow(String name) {
    return 'Approva, $name';
  }

  @override
  String revBooked(String name) {
    return '$name registrata';
  }

  @override
  String revBookedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrate',
      one: '1 registrata',
    );
    return '$_temp0';
  }

  @override
  String revIgnored(String name) {
    return '$name ignorata';
  }

  @override
  String get revNothing => 'Niente da rivedere';

  @override
  String revTally(int booked, int ignored) {
    String _temp0 = intl.Intl.pluralLogic(
      booked,
      locale: localeName,
      other: '$booked movimenti',
      one: '1 movimento',
    );
    return 'Oggi hai registrato $_temp0 e scartato $ignored.';
  }

  @override
  String get revTallyNone => 'Non è rimasto niente in sospeso.';

  @override
  String get revSources => 'Da dove leggo';

  @override
  String get revSourceEmail => 'Email di Widiba';

  @override
  String get revSourceRevolut => 'Notifiche di Revolut';

  @override
  String get revSourcePayPal => 'Notifiche di PayPal';

  @override
  String get revOnSingular => 'attiva';

  @override
  String get revOnPlural => 'attive';

  @override
  String get revOffSingular => 'spenta';

  @override
  String get revOffPlural => 'spente';

  @override
  String get revAllSeen => 'Tutte viste';

  @override
  String get revBackHome => 'Torna alla home';

  @override
  String get rcvOwe => 'Ti devono';

  @override
  String rcvOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Su $count spese condivise.',
      one: 'Su 1 spesa condivisa.',
    );
    return '$_temp0';
  }

  @override
  String rcvLine(String date, String owed, String received) {
    return '$date. $owed dovuti, $received ricevuti.';
  }

  @override
  String rcvLineNone(String date, String owed) {
    return '$date. $owed dovuti, niente ricevuto.';
  }

  @override
  String get rcvEmptyTitle => 'Niente da ricevere';

  @override
  String get rcvEmptyBody =>
      'Quando dividi una spesa, quello che ti devono compare qui.';

  @override
  String get statsScopeAll => 'Tutto';

  @override
  String statsReadingMonth(String flow, String month) {
    String _temp0 = intl.Intl.selectLogic(flow, {
      'expenses': 'Speso a $month',
      'income': 'Entrato a $month',
      'other': 'Netto di $month',
    });
    return '$_temp0';
  }

  @override
  String statsReadingDay(String flow, String date, String elide) {
    String _temp0 = intl.Intl.selectLogic(elide, {
      'yes': 'all\'$date',
      'other': 'al $date',
    });
    String _temp1 = intl.Intl.selectLogic(elide, {
      'yes': 'all\'$date',
      'other': 'al $date',
    });
    String _temp2 = intl.Intl.selectLogic(elide, {
      'yes': 'all\'$date',
      'other': 'al $date',
    });
    String _temp3 = intl.Intl.selectLogic(flow, {
      'expenses': 'Speso $_temp0',
      'income': 'Entrato $_temp1',
      'other': 'Netto $_temp2',
    });
    return '$_temp3';
  }

  @override
  String statsReadingYear(String flow, String year) {
    String _temp0 = intl.Intl.selectLogic(flow, {
      'expenses': 'Speso nel $year',
      'income': 'Entrato nel $year',
      'other': 'Netto del $year',
    });
    return '$_temp0';
  }

  @override
  String statsBudgetLeft(String free, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Restano $free di budget per $days giorni.',
      one: 'Restano $free di budget per 1 giorno.',
      zero: 'Restano $free di budget, oggi è l\'ultimo giorno.',
    );
    return '$_temp0';
  }

  @override
  String statsBudgetOver(String amount, String limit) {
    return '$amount oltre il budget di $limit';
  }

  @override
  String statsBudgetUnder(String amount, String limit) {
    return '$amount sotto il budget di $limit';
  }

  @override
  String statsSameDate(String month, String amount) {
    return 'A $month, alla stessa data, eri a $amount.';
  }

  @override
  String get statsCumulative => 'Cumulato';

  @override
  String get statsPerDay => 'Al giorno';

  @override
  String statsChartBudget(String amount) {
    return 'Budget $amount';
  }

  @override
  String statsChartForecast(String amount) {
    return '$amount a fine mese';
  }

  @override
  String get statsTodayMark => 'oggi';

  @override
  String statsTileVs(String month) {
    return 'Su $month';
  }

  @override
  String get statsWhereTo => 'Dove sono andati';

  @override
  String get statsLegendBudget => 'budget';

  @override
  String get statsLegendOver => 'oltre il budget';

  @override
  String statsTagsNote(String amount) {
    return 'Le percentuali sono sul totale speso. Una spesa può avere più tag, o nessuno: $amount non ne hanno.';
  }

  @override
  String get statsLegendIn => 'Entrate, sopra';

  @override
  String get statsLegendOut => 'Uscite, sotto';

  @override
  String get statsLegendLoss => 'Mese in perdita';

  @override
  String statsInOut(String income, String expense) {
    return 'Entrate $income, uscite $expense.';
  }

  @override
  String statsSavedPct(int pct) {
    return 'Messo da parte il $pct%.';
  }

  @override
  String get statsMonthByMonth => 'Mese per mese';

  @override
  String get statsColExpenses => 'Uscite';

  @override
  String get statsColNet => 'Netto';

  @override
  String get statsAverage => 'Media';

  @override
  String statsEmptyTitle(String month) {
    return 'Niente a $month';
  }

  @override
  String statsEmptyTitleYear(String year) {
    return 'Niente nel $year';
  }

  @override
  String get statsEmptyBody =>
      'Non ci sono movimenti in questo mese. Scorri la scala qui sopra per cambiare periodo.';

  @override
  String get statsEmptyBodyYear =>
      'Non ci sono movimenti quest\'anno. Scorri la scala qui sopra per cambiare periodo.';

  @override
  String statsCatMonth(String month, int pct) {
    return 'A $month, $pct% del totale';
  }

  @override
  String statsCatYear(String year, int pct) {
    return 'Nel $year, $pct% del totale';
  }

  @override
  String get statsTileAvgMonth => 'Media al mese';

  @override
  String get statsTileHighest => 'La più alta';

  @override
  String get statsLastTwelve => 'Ultimi dodici mesi';

  @override
  String statsAvgChart(String amount) {
    return 'media $amount';
  }

  @override
  String get statsYourShare => 'tua parte';

  @override
  String get pivaDlOriginOfficial => 'Scadenza ufficiale';

  @override
  String get pivaDlOriginEstimate => 'Stima';

  @override
  String get pivaDlPaidNo => 'No';

  @override
  String get pivaDlUnpaid => 'Non pagata';

  @override
  String get pivaDlChangeDay => 'Cambia il giorno';

  @override
  String get pivaProfileTitle => 'Profilo';

  @override
  String get pivaProfileMinisterial => 'ministeriale';

  @override
  String pivaProfileStartupUntil(String year) {
    return 'Fino al $year';
  }

  @override
  String get pivaProfileStartupReduced => 'Ridotta per i primi cinque anni';

  @override
  String get pivaProfileCategories => 'Categorie che contano';

  @override
  String get pivaProfileNoneChosen => 'Nessuna';

  @override
  String get pivaDeclEntryTitle => 'L\'anno prima';

  @override
  String pivaDeclEntryLabel(String year) {
    return 'Incassato nel $year';
  }

  @override
  String pivaDeclEntryGross(String integrativo) {
    String _temp0 = intl.Intl.selectLogic(integrativo, {
      'yes': ', contributo integrativo compreso',
      'other': '',
    });
    return 'Lordo, come arrivato in banca$_temp0.';
  }

  @override
  String pivaDeclEntryStart(String date, String year, String amount) {
    return 'Il registro comincia il $date e per quell\'anno segna $amount.';
  }

  @override
  String pivaDeclEntryStartOnly(String date) {
    return 'Il registro comincia il $date.';
  }

  @override
  String get pivaDeclEntryEmpty => 'Il registro non ha ancora movimenti.';

  @override
  String get pivaDeclFromLedger => 'Dal registro';

  @override
  String get setErrName => 'Scrivi un nome.';

  @override
  String get setWalletDefault => 'Predefinito';

  @override
  String setWalletDefaultSince(String date) {
    return 'Predefinito, dal $date';
  }

  @override
  String get setWalletDefaultAll => 'Predefinito, tutti i movimenti';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonNo => 'No';

  @override
  String get setFieldIcon => 'Icona';

  @override
  String get intTabCloud => 'Cloud';

  @override
  String get intTabBank => 'Banca';

  @override
  String get intTabBackup => 'Backup';

  @override
  String get intLastSync => 'Ultima sincronizzazione';

  @override
  String intSyncInStep(String day) {
    return '$day. Telefono e server sono allineati.';
  }

  @override
  String intSyncDetail(String day, String detail) {
    return '$day. $detail';
  }

  @override
  String intSyncFailed(String day) {
    return '$day. Non è andata a buon fine.';
  }

  @override
  String get intSyncExpired => 'Sessione scaduta. Accedi di nuovo.';

  @override
  String get intServerTitle => 'Cambiare server';

  @override
  String get intDriveBackupNow => 'Esegui backup ora su Drive';

  @override
  String get intDriveRestore => 'Ripristina da Drive';

  @override
  String get intSheetUpdate => 'Aggiorna il foglio ora';

  @override
  String intSheetLast(String when) {
    return 'Ultima volta $when';
  }

  @override
  String get intWidiba => 'Email Widiba';

  @override
  String get intWidibaSub => 'Bozze da widiba@widiba.it';

  @override
  String get intReadEmails => 'Leggi le email ora';

  @override
  String get intRevolut => 'Notifiche Revolut';

  @override
  String get intRevolutSub => 'Bozze dalle notifiche push';

  @override
  String get intPayPal => 'Notifiche PayPal';

  @override
  String get intPayPalSub => 'Soldi ricevuti e inviati';

  @override
  String get intReadNotifications => 'Leggi le notifiche ora';

  @override
  String get intStatement => 'Importa estratto Revolut';

  @override
  String get intStatementSub => 'Da CSV, salta i doppioni';

  @override
  String get intCaptureLabel => 'Cattura dalle notifiche';

  @override
  String get intAccessMissing => 'Manca l\'accesso';

  @override
  String get intAccessMissingBody =>
      'Senza, le notifiche di Revolut e PayPal non diventano bozze.';

  @override
  String get intAccessGranted => 'Accesso concesso';

  @override
  String get intAccessGrantedBody =>
      'Le notifiche di Revolut e PayPal diventano bozze.';

  @override
  String get intCaptureOff => 'Cattura spenta';

  @override
  String get intCaptureOffBody =>
      'Accendi Revolut o PayPal per leggere le loro notifiche.';

  @override
  String intBackupWhen(String day) {
    return '$day, riuscito.';
  }

  @override
  String get intAutoBackupSub => 'Ogni giorno, anche su Drive se connesso';

  @override
  String get intBackupTime => 'Orario';

  @override
  String get intBackupFolder => 'Cartella';

  @override
  String get intFolderDefault => 'Predefinita (interna)';

  @override
  String get intFileGroup => 'File';

  @override
  String get intExportSub => 'Un file sul telefono';

  @override
  String get intImportSub => 'Ripristina da un file';

  @override
  String get intImportTitle => 'Importare il backup?';

  @override
  String get intImportBody =>
      'Sostituirà tutti i dati attuali. L\'azione non si può annullare.';

  @override
  String get intImport => 'Importa';

  @override
  String get authBalanceOff => 'Saldo';

  @override
  String get authShow => 'Mostra';

  @override
  String get authHide => 'Nascondi';

  @override
  String get authSameCredentials =>
      'Le stesse credenziali della Ledger sul web';

  @override
  String get authServerSilent => 'non risponde';

  @override
  String get authServerDownTitle => 'Il server non risponde';

  @override
  String get authServerSheet => 'Server';

  @override
  String get authServerHint =>
      'Il telefono deve essere sulla stessa rete Wi-Fi del server. L\'indirizzo è quello del PocketBase di casa.';

  @override
  String get authBack => 'Indietro';

  @override
  String get authTryAgain => 'Prova di nuovo';

  @override
  String get authFirstAlignment => 'Primo allineamento';

  @override
  String get authOnServer => 'Sul server';

  @override
  String get authOnPhone => 'Sul telefono';

  @override
  String authTransactionsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'movimenti',
      one: 'movimento',
    );
    return '$_temp0';
  }

  @override
  String get authCaptionPhoneEmpty =>
      'Il telefono è vuoto: conviene scaricare tutto dal server. Si può rifare in Impostazioni, Integrazioni.';

  @override
  String get authCaptionServerEmpty =>
      'Il server è vuoto: conviene caricare i dati del telefono. Si può rifare in Impostazioni, Integrazioni.';

  @override
  String get authCaptionBoth =>
      'Telefono e server hanno entrambi dei dati: scegli quale dei due è giusto. Si può rifare in Impostazioni, Integrazioni.';

  @override
  String get authCaptionNone =>
      'Non c\'è niente da allineare: puoi iniziare da zero.';

  @override
  String get authNothingToDownload => 'Non c\'è niente da scaricare';

  @override
  String get authNothingToUpload => 'Non c\'è niente da caricare';

  @override
  String get authDownloading => 'Scarico dal server';

  @override
  String get authUploading => 'Carico sul server';

  @override
  String get authRestoring => 'Ripristino il backup';

  @override
  String authOfTotal(String total) {
    return 'di $total';
  }

  @override
  String get authDownloadFirst => 'Prima conti e categorie, poi i movimenti.';

  @override
  String get authDownloadMore =>
      'Conti e categorie sono già arrivati. Mancano ancora dei movimenti.';

  @override
  String get authUploadCaption =>
      'Invio conti, categorie e movimenti. Ci vuole un attimo.';

  @override
  String get authRestoreCaption => 'Leggo il file e lo carico sul server.';

  @override
  String get authNameWhileWaiting => 'Intanto, come ti chiamo?';

  @override
  String get authNameTitle => 'Come ti chiamo?';

  @override
  String get authNameHint => 'Il tuo nome';

  @override
  String get authNameNote =>
      'Serve solo per salutarti in home. Lo cambi quando vuoi nel profilo.';

  @override
  String get authStart => 'Inizia';

  @override
  String get authAllDone => 'Tutto fatto.';

  @override
  String get authDownloadSetupSubtitle => 'Scarica i dati su questo telefono';
}
