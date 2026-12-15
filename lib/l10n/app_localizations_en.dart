// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonError => 'Error';

  @override
  String get commonNone => 'None';

  @override
  String get commonIncome => 'Income';

  @override
  String get commonExpense => 'Expense';

  @override
  String get commonTransfer => 'Transfer';

  @override
  String get commonDate => 'Date';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonWallet => 'Account';

  @override
  String get commonTags => 'Tags';

  @override
  String get commonSystem => 'System';

  @override
  String get authLoginFailed => 'Login failed';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLogIn => 'Sign in';

  @override
  String get authSetServer => 'Set server';

  @override
  String authNameMinLength(int min) {
    return 'The name must be at least $min characters';
  }

  @override
  String get authCheckingServer => 'Checking the server…';

  @override
  String get authServerUnreachable => 'The server isn\'t answering.';

  @override
  String get authRetrySubtitle => 'Check the server connection again';

  @override
  String get authUseServerData => 'Use the server\'s data';

  @override
  String authUseServerDataSubtitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transactions',
      one: '1 transaction',
    );
    return 'Downloads $_temp0 to this phone';
  }

  @override
  String get authUploadDeviceData => 'Upload the phone\'s';

  @override
  String authUploadDeviceDataSubtitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transactions',
      one: '1 transaction',
    );
    return 'Sends $_temp0 to the server';
  }

  @override
  String get authRestoreBackup => 'Restore a backup';

  @override
  String get authRestoreBackupSubtitle =>
      'From a JSON file, then uploads it to the server';

  @override
  String get authContinueWithoutSync => 'Later';

  @override
  String get authContinueWithoutSyncSubtitle =>
      'Leaves the phone and the server as they are';

  @override
  String get authActionDownload => 'Download';

  @override
  String get authActionUpload => 'Upload';

  @override
  String get authActionRestore => 'Restore';

  @override
  String authActionFailed(String action, String error) {
    return '$action failed: $error';
  }

  @override
  String get authProfileTitle => 'Profile';

  @override
  String get authUser => 'User';

  @override
  String get authAvatarUpdated => 'Profile picture updated';

  @override
  String authAvatarSaveError(String error) {
    return 'Error saving image: $error';
  }

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authNavDashboard => 'Dashboard';

  @override
  String get authNavHistory => 'Transactions';

  @override
  String get authNavStats => 'Stats';

  @override
  String get authNavSettings => 'Settings';

  @override
  String get dashConnectivityIssue => 'Connectivity Issue';

  @override
  String get dashConnectivityMessage =>
      'Unable to reach the server. Please check your connection.';

  @override
  String get dashSyncFailed => 'Sync Failed';

  @override
  String get dashNoAccounts => 'No accounts found';

  @override
  String get dashErrorCalculatingStats => 'Error calculating stats';

  @override
  String get dashSetUpBudgets => 'Set up budgets';

  @override
  String get dashSetUpBudgetsSubtitle => 'Track category spending each month';

  @override
  String get dashMonthlyBudgetLabel => 'Monthly budget';

  @override
  String get dashCategoriesLabel => 'Categories';

  @override
  String get dashNoSpendYet => 'Nothing spent yet';

  @override
  String get dashTotalBalance => 'Total Balance';

  @override
  String get dashTrend30d => '30d';

  @override
  String get dashWalletsLabel => 'Accounts';

  @override
  String get dashWalletsLoadError => 'Couldn\'t load accounts';

  @override
  String get dashNoWallets => 'No accounts yet';

  @override
  String dashWalletsMore(int count) {
    return '$count more';
  }

  @override
  String get dashStatIn => 'In';

  @override
  String get dashStatOut => 'Out';

  @override
  String get dashStatNet => 'Net';

  @override
  String get dashStillOwedLabel => 'Still owed';

  @override
  String dashPerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String get dashPlansLabel => 'Plans';

  @override
  String dashMorePlans(int count) {
    return '+$count more';
  }

  @override
  String dashNextDue(String date) {
    return 'Next $date';
  }

  @override
  String get dashRecentLabel => 'Recent';

  @override
  String dashLastCount(int count) {
    return 'Last $count';
  }

  @override
  String get dashAllLabel => 'All';

  @override
  String get dashNoTransactions => 'No transactions yet';

  @override
  String get dashYesterdayShort => 'YDA';

  @override
  String dashDaysAgoShort(int days) {
    return '${days}D';
  }

  @override
  String get dashToReceive => 'To receive';

  @override
  String dashOwedReceived(String owed, String received) {
    return '$owed owed · $received received';
  }

  @override
  String dashOpenToReceive(String title, String amount) {
    return 'Open $title, $amount to receive';
  }

  @override
  String get budgetScreenTitle => 'Budget';

  @override
  String get budgetTracked => 'Tracked';

  @override
  String get budgetUntracked => 'No limit';

  @override
  String get budgetNoCategories => 'No expense categories';

  @override
  String get budgetEmptyHint =>
      'Add expense categories first to start tracking budgets.';

  @override
  String get budgetUpdated => 'Budget updated';

  @override
  String budgetSaveError(String error) {
    return 'Error saving budget: $error';
  }

  @override
  String get budgetMonthlyLimit => 'Monthly limit';

  @override
  String get budgetEnterLimit => 'Enter limit';

  @override
  String get budgetMustBePositive => 'Must be positive';

  @override
  String get budgetClear => 'Clear';

  @override
  String get budgetUpdate => 'Update';

  @override
  String get budgetCleared => 'Budget cleared';

  @override
  String budgetUsage(String month) {
    return 'Used, $month';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetPaceAhead(String amount) {
    return '$amount ahead of pace.';
  }

  @override
  String get budgetPaceUnder => 'Under pace.';

  @override
  String budgetOverDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You have used up the budget with $days days still ahead.',
      one: 'You have used up the budget with 1 day still ahead.',
    );
    return '$_temp0';
  }

  @override
  String get budgetOverLastDay =>
      'You have used up the budget, and today is the last day of the month.';

  @override
  String get budgetInstallments => 'Installment payments';

  @override
  String get budgetSortByName => 'Sort by name';

  @override
  String get budgetSortByUse => 'Sort by use';

  @override
  String get budgetNoLimits => 'No limits yet';

  @override
  String get budgetNoLimitsHint =>
      'Give a category a monthly limit and its spending is tracked here.';

  @override
  String budgetSpentThisMonth(String amount, String month) {
    return 'You have already spent $amount in $month.';
  }

  @override
  String budgetNothingSpent(String month) {
    return 'You have not spent anything in $month yet.';
  }

  @override
  String get instScreenTitle => 'Installments';

  @override
  String get instActive => 'Active';

  @override
  String get instSettled => 'Settled';

  @override
  String get instStillOwed => 'Still to pay';

  @override
  String instMonthlyActive(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active plans',
      one: '1 active plan',
    );
    return '$amount a month, $_temp0.';
  }

  @override
  String get instDeletePlanTitle => 'Delete plan?';

  @override
  String instDeletePlanBody(String name) {
    return '“$name” will be removed. Linked transactions stay in the ledger.';
  }

  @override
  String instPerMo(String amount) {
    return '$amount a month';
  }

  @override
  String get instSettledLabel => 'Settled';

  @override
  String get instNoPlans => 'No plans yet';

  @override
  String get instEmptyHint =>
      'Add a purchase you are paying in monthly installments and this tracks what you still owe.';

  @override
  String get instAddPlan => 'Add a plan';

  @override
  String instSaveError(String error) {
    return 'Error saving plan: $error';
  }

  @override
  String get instNewPlan => 'New plan';

  @override
  String get instEditPlan => 'Edit plan';

  @override
  String get instWhatFor => 'What is it for';

  @override
  String get instRequired => 'Required';

  @override
  String get instTotal => 'Total';

  @override
  String get instInvalid => 'Invalid';

  @override
  String get instMustBePositive => 'Must be positive';

  @override
  String get instAtLeast1 => 'At least 1';

  @override
  String instAtMost(int max) {
    return 'At most $max';
  }

  @override
  String get instFewer => 'One installment fewer';

  @override
  String get instMore => 'One installment more';

  @override
  String get instRatesLabel => 'Installments';

  @override
  String get instPerRateHint => 'Monthly installment appears here';

  @override
  String get instFirstRateOn => 'First installment on';

  @override
  String get instCategoryOptional => 'Category (optional)';

  @override
  String get instWalletOptional => 'Account (optional)';

  @override
  String get instUpdatePlan => 'Update plan';

  @override
  String get instAllAccounted =>
      'Every installment due so far is accounted for.';

  @override
  String get instUnlink => 'Unlink';

  @override
  String get instNoCandidates => 'No unlinked expenses to attach.';

  @override
  String get instAttachPayment => 'Attach a payment';

  @override
  String instPaidLinked(int paid, int total, int linked) {
    return '$paid/$total paid, $linked linked';
  }

  @override
  String instRemaining(String amount) {
    return '$amount left';
  }

  @override
  String instNextRate(String amount, String date, String elide) {
    return '$amount on $date';
  }

  @override
  String get instMonthlyRate => 'Monthly installment';

  @override
  String instPreview(int count, String amount, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count installments',
      one: '1 installment',
    );
    return '$_temp0 of $amount, the last in $month.';
  }

  @override
  String instRateSuffix(String amount) {
    return ', $amount each';
  }

  @override
  String get instLinkedPayments => 'Linked payments';

  @override
  String instLinkedOf(int linked, int due) {
    return '$linked of $due';
  }

  @override
  String instMissing(int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing installments that fell due have no transaction.',
      one: '1 installment that fell due has no transaction.',
    );
    return '$_temp0';
  }

  @override
  String get pivaTitle => 'Partita IVA';

  @override
  String get pivaSettingsSubtitle =>
      'Regime forfettario: income, tax and contributions';

  @override
  String get pivaEmptyHint =>
      'Set up your Partita IVA to see your compensi, the estimate of tax and contributions, and your deadlines. You need the ATECO code, the year you opened and the fund.';

  @override
  String get pivaTileAverage => 'Average a month';

  @override
  String get pivaTilePayments => 'Receipts';

  @override
  String get pivaTileBest => 'Best month';

  @override
  String pivaNoIncome(String year) {
    return 'No incassi in $year yet.';
  }

  @override
  String pivaNoIncomeHint(String categories) {
    return 'Income filed under $categories shows up here.';
  }

  @override
  String get pivaNoIncomeNoCategories =>
      'Pick the income categories in your profile and they show up here.';

  @override
  String get pivaReconIntegrativo => 'Contributo integrativo, to remit';

  @override
  String get pivaReconBank => 'Incassi at the bank';

  @override
  String get pivaEstimateFoot =>
      'An estimate from the income in the ledger. Your accountant\'s figures replace it.';

  @override
  String pivaChartSemantics(String year, String total, String prior) {
    return 'Compensi by month in $year, $total in total, against $prior';
  }

  @override
  String get pivaProfileEdit => 'Edit profile';

  @override
  String get pivaProfileAtecoLabel => 'ATECO code';

  @override
  String get pivaProfileAtecoNote =>
      'The code is read as ATECO 2007. The coefficient stays editable.';

  @override
  String pivaProfileMinisterialGroup(String pct) {
    return 'Ministerial group: $pct%';
  }

  @override
  String get pivaProfileUseIt => 'Use it';

  @override
  String get pivaProfileNoGroup =>
      'No ministerial group for this code — enter the coefficient by hand.';

  @override
  String get pivaProfileStartYearLabel => 'Opened in';

  @override
  String get pivaProfileStartupRate => '5% rate';

  @override
  String get pivaProfileFundLabel => 'Fund';

  @override
  String get pivaProfileFundNameLabel => 'Fund name';

  @override
  String get pivaProfileOptional => 'Optional';

  @override
  String get pivaProfileIntegrativoNote =>
      'Incassi are taken to include the contributo integrativo, which is carved out and shown as an amount to remit.';

  @override
  String get pivaProfileIncomeCategoriesLabel =>
      'Categories that count as incassi';

  @override
  String get pivaProfileNoIncomeCategories =>
      'No income categories yet — add one in Settings.';

  @override
  String get pivaProfileSave => 'Save profile';

  @override
  String pivaProfileSaveError(String error) {
    return 'Error saving profile: $error';
  }

  @override
  String get pivaProfileSetUp => 'Set up the profile';

  @override
  String get pivaProfileErrAteco =>
      'Enter the ATECO code as digits and dots, like 62.01.00.';

  @override
  String get pivaProfileErrCoefficient =>
      'Enter the coefficiente di redditività as a percentage, up to 100.';

  @override
  String get pivaProfileErrStartYear =>
      'Enter the year the partita IVA was opened.';

  @override
  String get pivaProfileErrFund => 'Pick a fund.';

  @override
  String get pivaProfileErrSubjective =>
      'Enter the contributo soggettivo as a percentage, up to 100.';

  @override
  String get pivaProfileErrIntegrative =>
      'Enter the contributo integrativo as a percentage, up to 100.';

  @override
  String get pivaProfileErrMinimums =>
      'Enter the minimum contributions as amounts, like 1234.56.';

  @override
  String get pivaProfileErrCategories => 'Pick at least one income category.';

  @override
  String get pivaDlTitle => 'Deadlines';

  @override
  String get pivaDlAdd => 'Add deadline';

  @override
  String pivaDlCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deadlines',
      one: '1 deadline',
    );
    return '$_temp0';
  }

  @override
  String get pivaDlOverdue => 'Overdue';

  @override
  String get pivaDlNotRecorded => 'Not recorded';

  @override
  String get pivaDlNext => 'Next deadline';

  @override
  String get pivaDlNothingUpcoming => 'nothing upcoming';

  @override
  String get pivaDlGroupUnrecorded => 'Past, not recorded';

  @override
  String get pivaDlGroupPaid => 'Paid';

  @override
  String pivaDlPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get pivaDlNoDate => 'No date';

  @override
  String get pivaDlTypePassThrough =>
      'Integrativo · pass-through, not deductible';

  @override
  String get pivaDlMarkPaid => 'Mark paid';

  @override
  String get pivaDlEmpty =>
      'No deadlines yet. They appear once your ledger has income in the categories of your profile.';

  @override
  String get pivaDlNew => 'New deadline';

  @override
  String get pivaDlEdit => 'Edit deadline';

  @override
  String get pivaDlKind => 'Kind';

  @override
  String get pivaDlLabel => 'Label';

  @override
  String get pivaDlLabelHint => 'Rata rottamazione, bollo…';

  @override
  String get pivaDlDueOn => 'Due on';

  @override
  String get pivaDlPickDate => 'Pick a date';

  @override
  String get pivaDlNote => 'Note';

  @override
  String get pivaDlPaid => 'Paid';

  @override
  String get pivaDlPaidOnLabel => 'Paid on';

  @override
  String get pivaDlErrAmount => 'Enter an amount, zero or more.';

  @override
  String get pivaDlErrDue => 'Pick the due date.';

  @override
  String get pivaDlErrLabel => 'Say what this deadline is.';

  @override
  String get pivaDlBackToEstimate => 'Back to estimate';

  @override
  String get pivaDlRevertTitle => 'Back to the estimate?';

  @override
  String pivaDlRevertBody(String label) {
    return 'The amount and payment saved for \"$label\" are removed and the estimate takes their place.';
  }

  @override
  String get pivaDlDeleteTitle => 'Delete this deadline?';

  @override
  String pivaDlDeleteBody(String label) {
    return '\"$label\" is removed from the calendar.';
  }

  @override
  String pivaDlSaveError(String error) {
    return 'Couldn\'t save the deadline. $error';
  }

  @override
  String pivaDlDeleteError(String error) {
    return 'Couldn\'t remove the deadline. $error';
  }

  @override
  String pivaRemTitleDays(int days) {
    return 'Partita IVA · due in $days days';
  }

  @override
  String get pivaRemTitleTomorrow => 'Partita IVA · due tomorrow';

  @override
  String get pivaRemTitleToday => 'Partita IVA · due today';

  @override
  String pivaRemBody(String label, String date, String amount) {
    return '$label · $date · $amount';
  }

  @override
  String pivaRemBodyEstimate(String label, String date, String amount) {
    return '$label · $date · about $amount (estimate)';
  }

  @override
  String get pivaRemSummary => 'Partita IVA deadlines';

  @override
  String get pivaRemSwitch => 'Partita IVA deadlines';

  @override
  String get pivaRemSwitchSubtitle =>
      '30, 7 and 1 day before and on the day, at 9:00';

  @override
  String get pivaRemNoProfile => 'Set up the Partita IVA profile first';

  @override
  String get pivaRemMasterOff => 'Turn on push notifications first';

  @override
  String get pivaRemBlocked => 'Notifications are blocked by the system';

  @override
  String pivaDeclBannerTitle(String year) {
    return 'The ledger doesn\'t cover all of $year';
  }

  @override
  String pivaDeclBannerStart(String date, String year, String next) {
    return 'It starts on $date. The saldo $year and the acconti $next rest on what you collected that year.';
  }

  @override
  String pivaDeclBannerEmpty(String year, String next) {
    return 'It has no transactions yet. The saldo $year and the acconti $next rest on what you collected that year.';
  }

  @override
  String get pivaDeclared => 'declared';

  @override
  String pivaDeclFieldLabel(String year) {
    return 'Collected in $year (€)';
  }

  @override
  String get pivaDeclFieldNote =>
      'Gross, as banked. Empty: read from the ledger.';

  @override
  String get pivaDeclFieldNoteCassa =>
      'Gross, as banked, contributo integrativo included. Empty: read from the ledger.';

  @override
  String pivaDeclFieldError(String year) {
    return 'Enter what you collected in $year as an amount, like 41600.';
  }

  @override
  String pivaDeclPrior(String year, String amount) {
    return '$year declared: $amount';
  }

  @override
  String pivaDeclChartNote(String year, String gross, String total) {
    return '$year was declared as one yearly figure — $gross collected, $total compensi. There are no months to draw.';
  }

  @override
  String pivaDeclChartPriorNote(String year) {
    return '$year: declared as a yearly total, no months to compare';
  }

  @override
  String pivaDeclChartSemantics(String year, String total) {
    return 'Compensi by month in $year, $total in total';
  }

  @override
  String pivaDeclEstimateFoot(String year) {
    return 'Compensi $year from the figure you declared. Your accountant\'s figures replace the estimate, deadline by deadline.';
  }

  @override
  String get pivaTabEstimate => 'Estimate';

  @override
  String pivaNextLine(String date, String when) {
    return '$date, $when.';
  }

  @override
  String pivaWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get pivaRulerToday => 'today';

  @override
  String pivaTileBy(String month) {
    return 'By $month';
  }

  @override
  String get pivaDlNone => 'none';

  @override
  String pivaDlPastCount(int count) {
    return '$count past';
  }

  @override
  String pivaThenIn(String year) {
    return 'Then, in $year';
  }

  @override
  String pivaItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get pivaKindEstimate => 'estimate';

  @override
  String get pivaKindOfficial => 'official';

  @override
  String get pivaAllDeadlines => 'All deadlines';

  @override
  String get pivaDlGroupDue => 'To pay';

  @override
  String get pivaDlPassThrough => 'pass-through';

  @override
  String get pivaDlMarkedPaid => 'Marked as paid.';

  @override
  String pivaPctUp(int percent, String year, String article, String same) {
    String _temp0 = intl.Intl.selectLogic(same, {
      'yes': ', at the same date',
      'other': '',
    });
    return '$percent% more than $year$_temp0.';
  }

  @override
  String pivaPctDown(int percent, String year, String article, String same) {
    String _temp0 = intl.Intl.selectLogic(same, {
      'yes': ', at the same date',
      'other': '',
    });
    return '$percent% less than $year$_temp0.';
  }

  @override
  String pivaPctFlat(String year, String same) {
    String _temp0 = intl.Intl.selectLogic(same, {
      'yes': ', at the same date',
      'other': '',
    });
    return 'The same as $year$_temp0.';
  }

  @override
  String pivaPctNew(String year) {
    return 'New: nothing was collected in $year.';
  }

  @override
  String get pivaLimitTitle => 'Flat-rate limit';

  @override
  String pivaLimitLeft(String amount) {
    return '$amount left';
  }

  @override
  String pivaLimitOver(String amount) {
    return '$amount over the limit';
  }

  @override
  String pivaLimitNote(String limit, String exit) {
    return 'Over $limit you leave the regime the year after, over $exit at once.';
  }

  @override
  String pivaNetEstimated(String year) {
    return 'Estimated net $year';
  }

  @override
  String pivaNetProvisional(String year) {
    return 'Estimated net $year, provisional';
  }

  @override
  String pivaKeepPct(int percent, String article) {
    return '$percent% of your compensi stays with you.';
  }

  @override
  String get pivaStay => 'You keep';

  @override
  String get pivaStepTitle => 'The tax, step by step';

  @override
  String get pivaDeclBannerLabel => 'Missing a figure';

  @override
  String pivaDeclWrite(String year) {
    return 'Write what you collected in $year';
  }

  @override
  String pivaDeclUseLedger(String amount) {
    return 'Use the ledger, $amount';
  }

  @override
  String get pivaEmptyTitle => 'Are you in the flat-rate regime?';

  @override
  String get importSelectWalletError => 'Please select an account';

  @override
  String importSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Successfully imported $count transactions',
      one: 'Successfully imported 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String importError(String error) {
    return 'Error importing: $error';
  }

  @override
  String get importSelectWalletTitle => 'Select Account';

  @override
  String get importPreviewTitle => 'Import preview';

  @override
  String get importToWallet => 'Import to account';

  @override
  String get importConfirm => 'Confirm import';

  @override
  String get importFoundLabel => 'Found in the file';

  @override
  String importCaptionQif(String total) {
    return 'Total $total. Swipe a row to take it off.';
  }

  @override
  String importCaptionStatement(String total) {
    return 'Total $total. The new ones land in To review.';
  }

  @override
  String get chartNoDataYear => 'No data available for this year';

  @override
  String chartWeekShort(int week) {
    return 'W$week';
  }

  @override
  String get uiSelectCategory => 'Select Category';

  @override
  String get uiNoCategories => 'No categories found';

  @override
  String get uiSelectWallet => 'Select Account';

  @override
  String get uiAllWallets => 'All Accounts';

  @override
  String get notifBackupDone => 'Auto-backup completed successfully.';

  @override
  String get notifBackupFailed => 'Auto-backup failed. Check settings.';

  @override
  String get notifBudgetAlertTitle => 'Budget Alert';

  @override
  String notifBudgetReached(String category) {
    return 'You\'ve reached your budget for $category!';
  }

  @override
  String notifBudgetUsedPct(String percent, String category) {
    return 'You\'ve used $percent% of your $category budget.';
  }

  @override
  String get notifDailyTitle => 'Track your expenses';

  @override
  String get notifDailyBody => 'Don\'t forget to log your spending for today!';

  @override
  String get notifBackupProgressTitle => 'Backup in progress...';

  @override
  String get notifBackupSuccessTitle => 'Backup Successful';

  @override
  String get notifBackupFailedTitle => 'Backup Failed';

  @override
  String get notifBackupProgressBody => 'Saving your data safely.';

  @override
  String get notifBackupSuccessBody => 'Your data has been backed up.';

  @override
  String get notifBackupErrorBody => 'There was an error during backup.';

  @override
  String get notifEmailIncome => 'Credit to review';

  @override
  String get notifBankDraftsSummary => 'Transactions to review';

  @override
  String get notifEmailReview => 'Bank transfer to review';

  @override
  String get notifEmailExpense => 'Payment to review';

  @override
  String get setSettings => 'Settings';

  @override
  String get setAccount => 'General';

  @override
  String get setProfile => 'Profile';

  @override
  String get setAppearance => 'Appearance';

  @override
  String get setAppearanceSubtitle => 'Theme and language';

  @override
  String get setPreferences => 'Preferences';

  @override
  String get setPreferencesSubtitle => 'Currency, notifications';

  @override
  String get setIntegrationsBackup => 'Integrations & Backup';

  @override
  String get setIntegrationsBackupSubtitle => 'Server, bank, backup';

  @override
  String get setData => 'Data';

  @override
  String get setAbout => 'About';

  @override
  String get setSourceCode => 'Source code';

  @override
  String get setSignOut => 'Sign out';

  @override
  String get setImportQuicken => 'Import from Quicken';

  @override
  String get setImportQuickenSubtitle => 'A .qif file';

  @override
  String get setSelectQifFile => 'Please select a .qif file';

  @override
  String get setLanguage => 'Language';

  @override
  String get setBrightness => 'Brightness';

  @override
  String get setPreview => 'Preview';

  @override
  String setPreviewFree(String month) {
    return 'free in $month';
  }

  @override
  String get setThemeLight => 'Light';

  @override
  String get setThemeDark => 'Dark';

  @override
  String get setAmoledBlack => 'AMOLED black';

  @override
  String get setAmoledBlackSubtitle => 'Pure black background in dark mode';

  @override
  String get setCategories => 'Categories';

  @override
  String get setTags => 'Tags';

  @override
  String get setWallets => 'Accounts';

  @override
  String get setNoCategories => 'No categories yet';

  @override
  String get setCreateFirstCategory => 'Create your first category';

  @override
  String get setNoTags => 'No tags yet';

  @override
  String get setNoWallets => 'No accounts yet';

  @override
  String get setExpenses => 'Expenses';

  @override
  String get setIncome => 'Income';

  @override
  String get setRestoreDefaults => 'Restore defaults';

  @override
  String get setRestoreDefaultsTitle => 'Restore defaults?';

  @override
  String get setRestoreCategoriesBody =>
      'This brings back default categories you deleted. Ones you renamed, and your own categories, are left as they are.';

  @override
  String get setRestoreTagsBody =>
      'This brings back default tags you deleted. Ones you renamed, and your own tags, are left as they are.';

  @override
  String get setRestore => 'Restore';

  @override
  String get setRestoreConfirmTitle => 'Replace this phone\'s data?';

  @override
  String get setRestoreConfirmBody =>
      'The backup replaces everything stored on this phone. This cannot be undone.';

  @override
  String get setCategoriesRestored => 'Default categories restored';

  @override
  String get setTagsRestored => 'Default tags restored';

  @override
  String get setNothingToRestore => 'Nothing to restore';

  @override
  String get setDeleteCategoryTitle => 'Delete category?';

  @override
  String get setDeleteTagTitle => 'Delete tag?';

  @override
  String get setDeleteWalletTitle => 'Delete account?';

  @override
  String setDeleteConfirmBody(String name) {
    return 'Are you sure you want to delete \'$name\'?';
  }

  @override
  String setDeleteWalletBody(String name) {
    return 'Delete \'$name\'? This won\'t delete transactions but they might become unassigned.';
  }

  @override
  String setErrorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get setNewCategory => 'New category';

  @override
  String get setEditCategory => 'Edit category';

  @override
  String get setFieldName => 'Name';

  @override
  String get setFieldDescription => 'Description (optional)';

  @override
  String get setIconGroupCommon => 'Common';

  @override
  String get setIconGroupFoodDrink => 'Food & Drink';

  @override
  String get setIconGroupTransport => 'Transport';

  @override
  String get setIconGroupShopping => 'Shopping';

  @override
  String get setIconGroupEntertainment => 'Entertainment';

  @override
  String get setIconGroupHealthPersonal => 'Health & Personal';

  @override
  String get setIconGroupHomeUtilities => 'Home & Utilities';

  @override
  String get setIconGroupWorkFinance => 'Work & Finance';

  @override
  String get setIconGroupTravel => 'Travel';

  @override
  String get setSaveCategory => 'Save category';

  @override
  String get setNewTag => 'New tag';

  @override
  String get setEditTag => 'Edit tag';

  @override
  String get setTagName => 'Tag name';

  @override
  String get setCreateTag => 'Create tag';

  @override
  String get setUpdateTag => 'Update tag';

  @override
  String get setNewWallet => 'New account';

  @override
  String get setEditWallet => 'Edit account';

  @override
  String get setInitialAmount => 'Initial amount';

  @override
  String get setStartingDate => 'Starting date';

  @override
  String get setAllTransactions => 'All transactions';

  @override
  String get setSetAsDefault => 'Set as default';

  @override
  String setWalletSince(String date) {
    return 'From $date';
  }

  @override
  String get setGeneral => 'General';

  @override
  String get setCurrency => 'Currency';

  @override
  String get setSelectCurrency => 'Select currency';

  @override
  String get setCurrencyEur => 'Euro';

  @override
  String get setCurrencyUsd => 'US Dollar';

  @override
  String get setCurrencyGbp => 'British Pound';

  @override
  String get setCurrencyJpy => 'Japanese Yen';

  @override
  String get setNotifications => 'Notifications';

  @override
  String get setFixPermissions => 'Fix permissions';

  @override
  String get setFixPermissionsSubtitle => 'Tap to enable notifications';

  @override
  String get setProfileAccount => 'Sign-in';

  @override
  String get setChangePicture => 'Change picture';

  @override
  String get setNotifBlockedTitle => 'The phone is blocking them';

  @override
  String get setNotifBlockedBody =>
      'No alert arrives until you give permission.';

  @override
  String get setNotifOnTitle => 'On';

  @override
  String get setNotifOnBody => 'Alerts reach this phone.';

  @override
  String get setNotifOffTitle => 'Off';

  @override
  String get setNotifOffBody => 'No alert arrives until you turn them on.';

  @override
  String get setSourceCodeSubtitle => 'Opens on GitHub';

  @override
  String get setPivaNotSet => 'Not set up';

  @override
  String get setPushNotifications => 'Push notifications';

  @override
  String get setPushNotificationsSubtitle => 'Main system alerts';

  @override
  String get setBudgetAlerts => 'Budget alerts';

  @override
  String get setBudgetAlertsSubtitle => 'Limit thresholds';

  @override
  String get setDailyReminder => 'Daily reminder';

  @override
  String get setDailyReminderSubtitle => 'Manual logging';

  @override
  String get setReminderTime => 'Reminder time';

  @override
  String get setIntegrations => 'Integrations';

  @override
  String get setServer => 'Server';

  @override
  String get setNotConfigured => 'Not configured';

  @override
  String get setSyncNow => 'Sync now';

  @override
  String get setPushEverything => 'Push everything';

  @override
  String get setPullEverything => 'Pull everything';

  @override
  String get setConfigureServerFirst => 'Configure the server URL first';

  @override
  String setSyncFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get setPbHost => 'Host or IP';

  @override
  String get setPbPort => 'Port';

  @override
  String get setConnectDrive => 'Connect Google Drive';

  @override
  String get setConnectDriveSubtitle => 'Cloud backup & restore';

  @override
  String get setDriveConnected => 'Drive Connected';

  @override
  String get setGoogleConnected => 'Successfully connected to Google';

  @override
  String setSignInFailed(String error) {
    return 'Sign in failed: $error';
  }

  @override
  String get setSignInCancelled => 'Sign-in was cancelled';

  @override
  String get setBackupDone => 'Backup successful';

  @override
  String setBackupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get setNoBackups => 'No backups found';

  @override
  String get setSelectBackup => 'Select Backup';

  @override
  String get setUnknown => 'Unknown';

  @override
  String get setRestoreDone => 'Restore successful';

  @override
  String setRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get setSpreadsheet => 'Spreadsheet';

  @override
  String get setSheetsConfig => 'Google Sheets Config';

  @override
  String get setSpreadsheetId => 'Spreadsheet ID';

  @override
  String get setSpreadsheetIdHint => 'From the Google Sheets URL';

  @override
  String get setSheetName => 'Sheet Name';

  @override
  String get setSheetNameHint => 'e.g., Spese';

  @override
  String get setNeverSynced => 'Never synced';

  @override
  String get setSearchWindow => 'Search window';

  @override
  String setDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get setCustom => 'Custom…';

  @override
  String get setDaysToScan => 'Days to scan';

  @override
  String get setDaysUnit => 'days';

  @override
  String setNewDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new transactions to review',
      one: '1 new transaction to review',
    );
    return '$_temp0';
  }

  @override
  String setUnreadEmails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unrecognized emails',
      one: '1 unrecognized email',
    );
    return '$_temp0';
  }

  @override
  String get setNoNewTransactions => 'No new transactions';

  @override
  String setEmailSyncFailed(String error) {
    return 'Email sync failed: $error';
  }

  @override
  String get setNotificationAccess => 'Notification access';

  @override
  String get setNotificationAccessBody =>
      'To read Revolut and PayPal notifications, Budgetti needs access to system notifications. Open settings?';

  @override
  String get setLater => 'Later';

  @override
  String get setOpenSettings => 'Open settings';

  @override
  String setUnreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unrecognized notifications',
      one: '1 unrecognized notification',
    );
    return '$_temp0';
  }

  @override
  String get setNoNewNotifications => 'No new notifications';

  @override
  String get setNotificationAccessMissing => 'Notification access not granted';

  @override
  String setNotificationReadFailed(String error) {
    return 'Reading notifications failed: $error';
  }

  @override
  String setCountToReview(int count) {
    return '$count to review';
  }

  @override
  String setCountAlreadyPresent(int count) {
    return '$count already present';
  }

  @override
  String setCountUnreadableRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unreadable rows',
      one: '1 unreadable row',
    );
    return '$_temp0';
  }

  @override
  String get setNoTransactionsInFile => 'No transactions found in the file';

  @override
  String get setReview => 'Review';

  @override
  String setStatementImportFailed(String error) {
    return 'Statement import failed: $error';
  }

  @override
  String get setAutoBackupToggle => 'Automatic backup';

  @override
  String get setLastBackup => 'Last backup';

  @override
  String get setNeverBackedUp => 'No backup yet';

  @override
  String get setExportBackup => 'Export backup (JSON)';

  @override
  String get setImportBackup => 'Import backup (JSON)';

  @override
  String get statsTitle => 'Stats';

  @override
  String statsError(String err) {
    return 'Error: $err';
  }

  @override
  String get statsTrends => 'Trends';

  @override
  String get statsCategories => 'Categories';

  @override
  String get statsNoTagsHint => 'No tagged expenses in this period.';

  @override
  String get statsTransactions => 'Transactions';

  @override
  String statsNoTransactionsIn(String label) {
    return 'No transactions in $label.';
  }

  @override
  String get statsScopeExpenses => 'Expenses';

  @override
  String get statsScopeIncome => 'Income';

  @override
  String get statsMonth => 'Month';

  @override
  String get statsYear => 'Year';

  @override
  String get statsPredicted => 'Predicted';

  @override
  String get txAllTime => 'All time';

  @override
  String get txAllWallets => 'All Accounts';

  @override
  String get txAlreadyInAccount => 'Already in the account';

  @override
  String get txApprove => 'Approve';

  @override
  String get txBetweenYourWallets => 'Between your accounts';

  @override
  String get txCategories => 'Categories';

  @override
  String get txCredit => 'Credit';

  @override
  String get txDateRange => 'Date range';

  @override
  String get txDetails => 'Details';

  @override
  String get txDestinationWallet => 'Destination account';

  @override
  String get txEditExpense => 'Edit expense';

  @override
  String get txEditIncome => 'Edit income';

  @override
  String get txEditTransfer => 'Edit transfer';

  @override
  String get txEmail => 'Email';

  @override
  String get txEnterAmount => 'Enter amount';

  @override
  String get txEnterDescription => 'Enter description';

  @override
  String get txEditAndApprove => 'Edit and approve';

  @override
  String txError(String error) {
    return 'Error: $error';
  }

  @override
  String txErrorLoadingAccounts(String error) {
    return 'Error loading accounts: $error';
  }

  @override
  String txErrorLoadingCategories(String error) {
    return 'Error loading categories: $error';
  }

  @override
  String txErrorLoadingTags(String error) {
    return 'Error loading tags: $error';
  }

  @override
  String get txExternalOutflow => 'Money going out';

  @override
  String get txFilterByWallet => 'Filter by Account';

  @override
  String get txFilters => 'Filters';

  @override
  String get txFrom => 'From';

  @override
  String get txFromEmail => 'From the message';

  @override
  String get txIgnore => 'Ignore';

  @override
  String get txInstallment => 'Installment';

  @override
  String txInstallmentOption(String amount, int count, int paid) {
    return '$amount × $count · $paid due so far';
  }

  @override
  String get txShared => 'Shared';

  @override
  String get txSharedOthersOwe => 'Shared — others owe';

  @override
  String get txNotShared => 'Not shared';

  @override
  String txOthersOwe(String amount) {
    return 'others owe $amount';
  }

  @override
  String get txSplitIn => 'Split in';

  @override
  String get txOfWhichIOffer => 'I offer';

  @override
  String get txAllAdvanced => 'All advanced';

  @override
  String get txEnterAmountFirst => 'Enter the amount first.';

  @override
  String get txShareInvalid =>
      'Enter what the others owe as an amount, or leave it empty.';

  @override
  String get txShareTooMuch =>
      'The others can\'t owe more than the whole expense.';

  @override
  String get txPaysBack => 'Pays back';

  @override
  String get txNotAReimbursement => 'Not a reimbursement';

  @override
  String get txLinkedMissing => 'Linked to an expense that is not there';

  @override
  String get txReimbursements => 'Reimbursements';

  @override
  String get txAttachReimbursement => 'Attach a reimbursement';

  @override
  String get txAttach => 'Attach';

  @override
  String get txUnlink => 'Unlink';

  @override
  String get txNoUnlinkedIncomes => 'No unlinked incomes to attach.';

  @override
  String txToReceive(String owed) {
    return '$owed to receive';
  }

  @override
  String txToReceiveReceived(String owed, String received) {
    return '$owed owed · $received received';
  }

  @override
  String get txSettled => 'settled';

  @override
  String txReimbursementSurplus(String amount) {
    return '+$amount reimbursement surplus';
  }

  @override
  String get txGiveUpRest => 'Give up the rest';

  @override
  String get txGiveUpRestTitle => 'Give up the rest?';

  @override
  String txGiveUpRestBody(String amount, String title) {
    return '$amount will not come back: it becomes part of your share of $title.';
  }

  @override
  String get txGiveUp => 'Give up';

  @override
  String get txPaysBackMarker => 'pays back';

  @override
  String get txPaysBackMissing => 'pays back · expense missing';

  @override
  String txDueShort(String amount) {
    return '$amount due';
  }

  @override
  String txMoreShort(String amount) {
    return '+$amount surplus';
  }

  @override
  String get txPaysBackShort => '← pays back';

  @override
  String get txPaysBackMissingShort => '← missing';

  @override
  String get txInvalidAmount => 'Invalid';

  @override
  String get txIsSameExpense => 'Is this the same expense?';

  @override
  String get txMovements => 'Transactions';

  @override
  String get txMovementUndecided => 'Transaction — to decide';

  @override
  String get txNewExpense => 'New expense';

  @override
  String get txNewIncome => 'New income';

  @override
  String get txNewTransfer => 'New transfer';

  @override
  String get txNoContent => '(no content)';

  @override
  String get txNoDifferent => 'No, it\'s different';

  @override
  String get txNoResults => 'No results';

  @override
  String get txNoResultsHint =>
      'Try another word, or widen the filters and period';

  @override
  String get txNoTransactionsPeriod => 'No transactions in this period';

  @override
  String get txNoTransactionsToReview => 'No transactions to review';

  @override
  String get txNoWalletSelected => 'No account selected';

  @override
  String get txNotARate => 'Not an installment';

  @override
  String get txNote => 'Note';

  @override
  String get txNoteHint => 'What was this for?';

  @override
  String get txNotification => 'Notification';

  @override
  String get txNowLooksDuplicate =>
      'It looks like a duplicate of a transaction already recorded — check it';

  @override
  String txOcrError(String error) {
    return 'OCR Error: $error';
  }

  @override
  String get txPayment => 'Payment';

  @override
  String get txPossiblyAlreadyRecorded => 'Possibly already recorded';

  @override
  String get txPleaseSelectOtherWallet =>
      'Please select a different destination account';

  @override
  String get txPleaseSelectWallet => 'Please select an account';

  @override
  String get txReceiptScanned => 'Receipt scanned';

  @override
  String get txResetAll => 'Reset all';

  @override
  String txReviewBannerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions to review',
      one: '1 transaction to review',
    );
    return '$_temp0';
  }

  @override
  String get txReviewInbox => 'To review';

  @override
  String get txScan => 'Scan';

  @override
  String get txSelect => 'Select';

  @override
  String get txSelectCategory => 'Select Category';

  @override
  String get txSelectDestination => 'Select destination';

  @override
  String get txSelectFromAccount => 'Select From Account';

  @override
  String get txSelectFromWallet => 'Select From Account';

  @override
  String get txSelectSource => 'Select source';

  @override
  String get txSelectToAccount => 'Select To Account';

  @override
  String get txSelectToWallet => 'Select To Account';

  @override
  String get txSelectWallet => 'Select account';

  @override
  String get txSearch => 'Search';

  @override
  String get txSearchClear => 'Clear';

  @override
  String get txClearSelection => 'Clear selection';

  @override
  String get txSelectAll => 'Select all';

  @override
  String get txDeselectAll => 'Deselect all';

  @override
  String get txSepaUndecided => 'SEPA transfer — to decide';

  @override
  String get txSourceWallet => 'Source account';

  @override
  String get txSwipeNext => 'Swipe for next transaction';

  @override
  String get txTo => 'To';

  @override
  String get txTransferDetails => 'Transfer Details';

  @override
  String get txTransactionAdded => 'Transaction added';

  @override
  String get txTransactionUpdated => 'Transaction updated';

  @override
  String txUnrecognizedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unrecognized messages',
      one: '1 unrecognized message',
    );
    return '$_temp0';
  }

  @override
  String get txUnrecognizedMessages => 'Unrecognized messages';

  @override
  String txUnreadableMessage(String kind, String source, String date) {
    return '$kind from $source on $date — couldn\'t read it';
  }

  @override
  String get txTitleLabel => 'Title';

  @override
  String get txUpdate => 'Update';

  @override
  String get txWhatKindOfTransfer => 'What kind of bank transfer is this?';

  @override
  String get txYesSame => 'Yes, it\'s the same';

  @override
  String get txYouReceived => 'You received';

  @override
  String get txYouSpent => 'You spent';

  @override
  String get txYouTransferred => 'You transferred';

  @override
  String get errNetwork =>
      'Couldn\'t reach the server. Check the connection and try again.';

  @override
  String errServer(int code) {
    return 'The server rejected the request (code $code).';
  }

  @override
  String get errUnexpected => 'Something went wrong. Try again.';

  @override
  String get commonDiscardTitle => 'Discard changes?';

  @override
  String get commonDiscardBody => 'What you typed here has not been saved.';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get commonKeepEditing => 'Keep editing';

  @override
  String homeBalanceOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Balance across $count accounts',
      one: 'Balance on 1 account',
    );
    return '$_temp0';
  }

  @override
  String homeBudgetOf(String month) {
    return '$month budget';
  }

  @override
  String homeBudgetFree(String amount) {
    return '$amount left';
  }

  @override
  String homeBudgetOver(String amount) {
    return '$amount over budget';
  }

  @override
  String get homeToday => 'today';

  @override
  String homeBudgetAhead(String spent, String limit, String ahead) {
    return 'Spent $spent of $limit, $ahead ahead of pace.';
  }

  @override
  String homeBudgetUnder(String spent, String limit) {
    return 'Spent $spent of $limit, under pace.';
  }

  @override
  String homeKeyNew(int count) {
    return '$count new';
  }

  @override
  String get homeNothing => 'nothing';

  @override
  String homeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get homeOverdue => 'overdue';

  @override
  String homeRunning(int count) {
    return '$count running';
  }

  @override
  String get homeComingUp => 'Coming up';

  @override
  String homeRateOf(int n, int total) {
    return 'Installment $n of $total';
  }

  @override
  String homeRateTitle(String name) {
    return '$name';
  }

  @override
  String get homeKeyRates => 'Installments';

  @override
  String movNetOf(String month, String income, String expense) {
    return 'Net for $month. Income $income, expenses $expense.';
  }

  @override
  String movNetPeriod(String income, String expense) {
    return 'Net for the period. Income $income, expenses $expense.';
  }

  @override
  String movNoneIn(String month) {
    return 'No transactions in $month.';
  }

  @override
  String movFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions found.',
      one: '1 transaction found.',
      zero: 'No transactions found.',
    );
    return '$_temp0';
  }

  @override
  String movFoundAverage(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions found',
      one: '1 transaction found',
    );
    return '$_temp0, $average per expense on average.';
  }

  @override
  String get movEmptyTitle => 'Nothing in this period';

  @override
  String get movEmptyBody =>
      'Add a transaction, or widen the period from the filters.';

  @override
  String get movEmptyAction => 'Add a transaction';

  @override
  String get movToday => 'Today';

  @override
  String get movYesterday => 'Yesterday';

  @override
  String movOwnShare(String amount) {
    return 'your share $amount';
  }

  @override
  String get movPresetThisMonth => 'This month';

  @override
  String get movPresetLast7 => '7 days';

  @override
  String get movPresetLast30 => '30 days';

  @override
  String get movPresetThisYear => 'This year';

  @override
  String get movPresetPick => 'Pick dates';

  @override
  String movShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count transactions',
      one: 'Show 1 transaction',
      zero: 'Nothing to show',
    );
    return '$_temp0';
  }

  @override
  String movSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String movDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count transactions?',
      one: 'Delete 1 transaction?',
    );
    return '$_temp0';
  }

  @override
  String movDeleteBody(String names, String total) {
    return '$names, $total in all. This cannot be undone.';
  }

  @override
  String movNamesJoin(String list, String last) {
    return '$list and $last';
  }

  @override
  String movNamesMore(String list, int count) {
    return '$list and $count more';
  }

  @override
  String get addDescription => 'Description';

  @override
  String get addSplit => 'Split';

  @override
  String get addSplitNo => 'No';

  @override
  String get addBackspace => 'Delete the last digit';

  @override
  String addTypicalSpend(String name, String amount) {
    return 'At $name you spend $amount on average.';
  }

  @override
  String get addHowMany => 'How many';

  @override
  String addPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'people',
      one: 'person',
    );
    return '$_temp0';
  }

  @override
  String get addOffered => 'Of which I offer';

  @override
  String get addOfferedLess => 'One fewer';

  @override
  String get addOfferedMore => 'One more';

  @override
  String get addAllAdvanced => 'I advanced it all';

  @override
  String get addDone => 'Done';

  @override
  String addSplitIn(int count) {
    return 'In $count';
  }

  @override
  String get addSplitAll => 'All';

  @override
  String addSplitSentence(String others, String own) {
    return 'The others owe you $others. Only your share, $own, counts.';
  }

  @override
  String addDateMoved(String when) {
    return 'Moved to $when. Turning faster jumps a week.';
  }

  @override
  String get addReimburses => 'Pays back';

  @override
  String addReimbursesNote(String title) {
    return 'Doesn\'t count as income: it closes what was owed for $title.';
  }

  @override
  String get addReimbursesMissing =>
      'Doesn\'t count as income: the expense it closes is no longer there.';

  @override
  String get detShared => 'Shared expense';

  @override
  String get detNotIncome => 'A reimbursement does not count as income.';

  @override
  String get detYours => 'Your share';

  @override
  String get detReceived => 'Received';

  @override
  String get detMissing => 'Missing';

  @override
  String get detBecomes => 'Becomes';

  @override
  String detBalance(String amount) {
    return 'balance $amount';
  }

  @override
  String detOthers(String amount) {
    return 'Others $amount';
  }

  @override
  String get detNotInstallment => 'Not an installment';

  @override
  String detPlanTitle(String name) {
    return '$name plan';
  }

  @override
  String detPlanFigures(int count, String amount) {
    return '$count × $amount';
  }

  @override
  String detPlanProgress(int paid, int count, int linked) {
    return '$paid of $count paid, $linked linked to a transaction.';
  }

  @override
  String get detOpenPlan => 'Open the plan';

  @override
  String get detReimbursements => 'Reimbursements';

  @override
  String get detLinkTitle => 'Link a reimbursement';

  @override
  String detLinkBody(String amount) {
    return '$amount still to come back. These are the incomes not yet linked.';
  }

  @override
  String get detLinkNone => 'No free income to link.';

  @override
  String get detLinked => 'Reimbursement linked';

  @override
  String get detUnlinked => 'Reimbursement unlinked';

  @override
  String get detUndo => 'Undo';

  @override
  String detRepaidOf(String date, String received, String owed) {
    return '$date, received $received of $owed';
  }

  @override
  String get detTransferNote =>
      'A transfer between your accounts: it counts as neither an expense nor an income.';

  @override
  String get detSwap => 'Swap the accounts';

  @override
  String get detEdit => 'Edit';

  @override
  String get detAmount => 'Amount';

  @override
  String get detNoPlans =>
      'No installment plans yet. Add one from Home, Installments.';

  @override
  String detPosition(int n, int m) {
    return '$n of $m';
  }

  @override
  String detSplitOffer(int count, int offered) {
    return 'In $count, I offer $offered';
  }

  @override
  String get detYourShare => 'Your share';

  @override
  String get detLinkBodyDone => 'These are the incomes not yet linked.';

  @override
  String get revOneByOne => 'One at a time';

  @override
  String get revList => 'List';

  @override
  String get revShowList => 'Show the list';

  @override
  String get revShowCards => 'Show one at a time';

  @override
  String revPosition(int n, int total) {
    return '$n of $total';
  }

  @override
  String revFromToday(String source, String time) {
    return '$source, today at $time';
  }

  @override
  String revFromDay(String source, String day) {
    return '$source, $day';
  }

  @override
  String revRowToday(String source) {
    return '$source, today';
  }

  @override
  String revRowYesterday(String source) {
    return '$source, yesterday';
  }

  @override
  String get revCategorySuggested => 'Category, suggested';

  @override
  String get revNoCategory => 'None';

  @override
  String get revPickAccount => 'Pick the account to book it on.';

  @override
  String get revDuplicateCaption =>
      'It may already be in the account. The dot marks what differs.';

  @override
  String get revFieldName => 'Name';

  @override
  String get revFieldAmount => 'Amount';

  @override
  String get revSameNote =>
      '“Yes” drops the draft and keeps the transaction you already have.';

  @override
  String get revUnreadFigure => 'I couldn\'t read it';

  @override
  String get revUnreadNotification => 'Notification with no readable amount';

  @override
  String get revUnreadEmail => 'Email with no readable amount';

  @override
  String get revUnreadCaption =>
      'It stays here until you decide: nothing is lost.';

  @override
  String get revRawText => 'Text received';

  @override
  String get revCopy => 'Copy';

  @override
  String get revCopied => 'Text copied';

  @override
  String get revFillByHand => 'Fill in by hand';

  @override
  String get revKindCaption =>
      'The message doesn\'t say whether the money left or was only moved.';

  @override
  String get revAnExpense => 'An expense';

  @override
  String get revMoneyOut => 'Money out';

  @override
  String get revATransfer => 'A transfer';

  @override
  String get revBetweenYours => 'Between your accounts';

  @override
  String get revToWhich => 'To which account';

  @override
  String get revApproveTransfer => 'Approve transfer';

  @override
  String revForeignCaption(String original) {
    return 'That is $original at today’s ECB rate. Correct it if the charge differs.';
  }

  @override
  String revForeignNoRate(String original) {
    return 'Type the amount in euros. The original is $original.';
  }

  @override
  String get revForeignNeedAmount => 'The amount in euros is needed.';

  @override
  String get revRowKind => 'Expense or transfer?';

  @override
  String get revRowForeign => 'Amount in euros to confirm';

  @override
  String get revRowUnreadable => 'I couldn\'t read it';

  @override
  String revRowNotification(String source) {
    return '$source notification';
  }

  @override
  String revRowEmail(String source) {
    return '$source email';
  }

  @override
  String revApproveReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approve the $count ready ones',
      one: 'Approve the ready one',
    );
    return '$_temp0';
  }

  @override
  String revApproveRow(String name) {
    return 'Approve, $name';
  }

  @override
  String revBooked(String name) {
    return '$name booked';
  }

  @override
  String revBookedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count booked',
      one: '1 booked',
    );
    return '$_temp0';
  }

  @override
  String revIgnored(String name) {
    return '$name ignored';
  }

  @override
  String get revNothing => 'Nothing to review';

  @override
  String revTally(int booked, int ignored) {
    String _temp0 = intl.Intl.pluralLogic(
      booked,
      locale: localeName,
      other: '$booked transactions',
      one: '1 transaction',
    );
    return 'Today you booked $_temp0 and ignored $ignored.';
  }

  @override
  String get revTallyNone => 'Nothing is left waiting.';

  @override
  String get revSources => 'Where I read from';

  @override
  String get revSourceEmail => 'Widiba emails';

  @override
  String get revSourceRevolut => 'Revolut notifications';

  @override
  String get revSourcePayPal => 'PayPal notifications';

  @override
  String get revOnSingular => 'on';

  @override
  String get revOnPlural => 'on';

  @override
  String get revOffSingular => 'off';

  @override
  String get revOffPlural => 'off';

  @override
  String get revAllSeen => 'All seen';

  @override
  String get revBackHome => 'Back to home';

  @override
  String get rcvOwe => 'You are owed';

  @override
  String rcvOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On $count shared expenses.',
      one: 'On 1 shared expense.',
    );
    return '$_temp0';
  }

  @override
  String rcvLine(String date, String owed, String received) {
    return '$date. $owed owed, $received received.';
  }

  @override
  String rcvLineNone(String date, String owed) {
    return '$date. $owed owed, nothing received.';
  }

  @override
  String get rcvEmptyTitle => 'Nothing to receive';

  @override
  String get rcvEmptyBody =>
      'When you split an expense, what you are owed appears here.';

  @override
  String get statsScopeAll => 'All';

  @override
  String statsReadingMonth(String flow, String month) {
    String _temp0 = intl.Intl.selectLogic(flow, {
      'expenses': 'Spent in $month',
      'income': 'Earned in $month',
      'other': 'Net for $month',
    });
    return '$_temp0';
  }

  @override
  String statsReadingDay(String flow, String date, String elide) {
    String _temp0 = intl.Intl.selectLogic(flow, {
      'expenses': 'Spent by $date',
      'income': 'Earned by $date',
      'other': 'Net by $date',
    });
    return '$_temp0';
  }

  @override
  String statsReadingYear(String flow, String year) {
    String _temp0 = intl.Intl.selectLogic(flow, {
      'expenses': 'Spent in $year',
      'income': 'Earned in $year',
      'other': 'Net for $year',
    });
    return '$_temp0';
  }

  @override
  String statsBudgetLeft(String free, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$free of budget left for $days days.',
      one: '$free of budget left for 1 day.',
      zero: '$free of budget left, today is the last day.',
    );
    return '$_temp0';
  }

  @override
  String statsBudgetOver(String amount, String limit) {
    return '$amount over the $limit budget';
  }

  @override
  String statsBudgetUnder(String amount, String limit) {
    return '$amount under the $limit budget';
  }

  @override
  String statsSameDate(String month, String amount) {
    return 'In $month, on the same date, you were at $amount.';
  }

  @override
  String get statsCumulative => 'Cumulative';

  @override
  String get statsPerDay => 'Per day';

  @override
  String statsChartBudget(String amount) {
    return 'Budget $amount';
  }

  @override
  String statsChartForecast(String amount) {
    return '$amount by month end';
  }

  @override
  String get statsTodayMark => 'today';

  @override
  String statsTileVs(String month) {
    return 'vs $month';
  }

  @override
  String get statsWhereTo => 'Where it went';

  @override
  String get statsLegendBudget => 'budget';

  @override
  String get statsLegendOver => 'over budget';

  @override
  String statsTagsNote(String amount) {
    return 'Percentages are of the total spent. An expense can have several tags, or none: $amount of it has none.';
  }

  @override
  String get statsLegendIn => 'Income, above';

  @override
  String get statsLegendOut => 'Expenses, below';

  @override
  String get statsLegendLoss => 'Month at a loss';

  @override
  String statsInOut(String income, String expense) {
    return 'Income $income, expenses $expense.';
  }

  @override
  String statsSavedPct(int pct) {
    return 'Put aside $pct%.';
  }

  @override
  String get statsMonthByMonth => 'Month by month';

  @override
  String get statsColExpenses => 'Expenses';

  @override
  String get statsColNet => 'Net';

  @override
  String get statsAverage => 'Average';

  @override
  String statsEmptyTitle(String month) {
    return 'Nothing in $month';
  }

  @override
  String statsEmptyTitleYear(String year) {
    return 'Nothing in $year';
  }

  @override
  String get statsEmptyBody =>
      'There are no transactions this month. Scroll the scale above to change the period.';

  @override
  String get statsEmptyBodyYear =>
      'There are no transactions this year. Scroll the scale above to change the period.';

  @override
  String statsCatMonth(String month, int pct) {
    return 'In $month, $pct% of the total';
  }

  @override
  String statsCatYear(String year, int pct) {
    return 'In $year, $pct% of the total';
  }

  @override
  String get statsTileAvgMonth => 'Monthly average';

  @override
  String get statsTileHighest => 'Highest';

  @override
  String get statsLastTwelve => 'Last twelve months';

  @override
  String statsAvgChart(String amount) {
    return 'average $amount';
  }

  @override
  String get statsYourShare => 'your share';

  @override
  String get pivaDlOriginOfficial => 'Official deadline';

  @override
  String get pivaDlOriginEstimate => 'Estimate';

  @override
  String get pivaDlPaidNo => 'No';

  @override
  String get pivaDlUnpaid => 'Not paid';

  @override
  String get pivaDlChangeDay => 'Change the day';

  @override
  String get pivaProfileTitle => 'Profile';

  @override
  String get pivaProfileMinisterial => 'ministerial';

  @override
  String pivaProfileStartupUntil(String year) {
    return 'Until $year';
  }

  @override
  String get pivaProfileStartupReduced => 'Reduced for the first five years';

  @override
  String get pivaProfileCategories => 'Categories that count';

  @override
  String get pivaProfileNoneChosen => 'None chosen';

  @override
  String get pivaDeclEntryTitle => 'Last year';

  @override
  String pivaDeclEntryLabel(String year) {
    return 'Collected in $year';
  }

  @override
  String pivaDeclEntryGross(String integrativo) {
    String _temp0 = intl.Intl.selectLogic(integrativo, {
      'yes': ', contributo integrativo included',
      'other': '',
    });
    return 'Gross, as banked$_temp0.';
  }

  @override
  String pivaDeclEntryStart(String date, String year, String amount) {
    return 'The ledger starts on $date and for $year it says $amount.';
  }

  @override
  String pivaDeclEntryStartOnly(String date) {
    return 'The ledger starts on $date.';
  }

  @override
  String get pivaDeclEntryEmpty => 'The ledger has no transactions yet.';

  @override
  String get pivaDeclFromLedger => 'From the ledger';

  @override
  String get setErrName => 'Enter a name.';

  @override
  String get setWalletDefault => 'Default';

  @override
  String setWalletDefaultSince(String date) {
    return 'Default, from $date';
  }

  @override
  String get setWalletDefaultAll => 'Default, all transactions';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get setFieldIcon => 'Icon';

  @override
  String get intTabCloud => 'Cloud';

  @override
  String get intTabBank => 'Bank';

  @override
  String get intTabBackup => 'Backup';

  @override
  String get intLastSync => 'Last sync';

  @override
  String intSyncInStep(String day) {
    return '$day. Phone and server are in step.';
  }

  @override
  String intSyncDetail(String day, String detail) {
    return '$day. $detail';
  }

  @override
  String intSyncFailed(String day) {
    return '$day. It did not go through.';
  }

  @override
  String get intSyncExpired => 'Session expired. Sign in again.';

  @override
  String get intServerTitle => 'Change server';

  @override
  String get intDriveBackupNow => 'Back up to Drive now';

  @override
  String get intDriveRestore => 'Restore from Drive';

  @override
  String get intSheetUpdate => 'Update the sheet now';

  @override
  String intSheetLast(String when) {
    return 'Last time $when';
  }

  @override
  String get intWidiba => 'Widiba emails';

  @override
  String get intWidibaSub => 'Drafts from widiba@widiba.it';

  @override
  String get intReadEmails => 'Read emails now';

  @override
  String get intRevolut => 'Revolut notifications';

  @override
  String get intRevolutSub => 'Drafts from push notifications';

  @override
  String get intPayPal => 'PayPal notifications';

  @override
  String get intPayPalSub => 'Money received and sent';

  @override
  String get intReadNotifications => 'Read notifications now';

  @override
  String get intStatement => 'Import Revolut statement';

  @override
  String get intStatementSub => 'From CSV, skips duplicates';

  @override
  String get intCaptureLabel => 'Capture from notifications';

  @override
  String get intAccessMissing => 'Access is missing';

  @override
  String get intAccessMissingBody =>
      'Without it, Revolut and PayPal notifications do not become drafts.';

  @override
  String get intAccessGranted => 'Access granted';

  @override
  String get intAccessGrantedBody =>
      'Revolut and PayPal notifications become drafts.';

  @override
  String get intCaptureOff => 'Capture is off';

  @override
  String get intCaptureOffBody =>
      'Turn on Revolut or PayPal to read their notifications.';

  @override
  String intBackupWhen(String day) {
    return '$day, succeeded.';
  }

  @override
  String get intAutoBackupSub => 'Every day, on Drive too if connected';

  @override
  String get intBackupTime => 'Time';

  @override
  String get intBackupFolder => 'Folder';

  @override
  String get intFolderDefault => 'Default (internal)';

  @override
  String get intFileGroup => 'File';

  @override
  String get intExportSub => 'A file on the phone';

  @override
  String get intImportSub => 'Restore from a file';

  @override
  String get intImportTitle => 'Import the backup?';

  @override
  String get intImportBody =>
      'It replaces all current data. This cannot be undone.';

  @override
  String get intImport => 'Import';

  @override
  String get authBalanceOff => 'Balance';

  @override
  String get authShow => 'Show';

  @override
  String get authHide => 'Hide';

  @override
  String get authSameCredentials =>
      'The same credentials as the Ledger on the web';

  @override
  String get authServerSilent => 'not answering';

  @override
  String get authServerDownTitle => 'The server isn\'t answering';

  @override
  String get authServerSheet => 'Server';

  @override
  String get authServerHint =>
      'The phone has to be on the same Wi-Fi network as the server. The address is your home PocketBase\'s.';

  @override
  String get authBack => 'Back';

  @override
  String get authTryAgain => 'Try again';

  @override
  String get authFirstAlignment => 'First alignment';

  @override
  String get authOnServer => 'On the server';

  @override
  String get authOnPhone => 'On the phone';

  @override
  String authTransactionsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'transactions',
      one: 'transaction',
    );
    return '$_temp0';
  }

  @override
  String get authCaptionPhoneEmpty =>
      'The phone is empty: it is best to download everything from the server. You can redo it in Settings, Integrations.';

  @override
  String get authCaptionServerEmpty =>
      'The server is empty: it is best to upload the phone\'s data. You can redo it in Settings, Integrations.';

  @override
  String get authCaptionBoth =>
      'The phone and the server both hold data: choose which of the two is right. You can redo it in Settings, Integrations.';

  @override
  String get authCaptionNone =>
      'There is nothing to line up: you can start from scratch.';

  @override
  String get authNothingToDownload => 'There is nothing to download';

  @override
  String get authNothingToUpload => 'There is nothing to upload';

  @override
  String get authDownloading => 'Downloading from the server';

  @override
  String get authUploading => 'Uploading to the server';

  @override
  String get authRestoring => 'Restoring the backup';

  @override
  String authOfTotal(String total) {
    return 'of $total';
  }

  @override
  String get authDownloadFirst =>
      'Accounts and categories first, then the transactions.';

  @override
  String get authDownloadMore =>
      'Accounts and categories are already here. Some transactions are still to come.';

  @override
  String get authUploadCaption =>
      'Sending accounts, categories and transactions. It takes a moment.';

  @override
  String get authRestoreCaption =>
      'Reading the file and uploading it to the server.';

  @override
  String get authNameWhileWaiting => 'Meanwhile, what should I call you?';

  @override
  String get authNameTitle => 'What should I call you?';

  @override
  String get authNameHint => 'Your name';

  @override
  String get authNameNote =>
      'It is only used to greet you on the home. You can change it any time in the profile.';

  @override
  String get authStart => 'Start';

  @override
  String get authAllDone => 'All done.';

  @override
  String get authDownloadSetupSubtitle => 'Downloads the data to this phone';
}
