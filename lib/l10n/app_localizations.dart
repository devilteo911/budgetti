import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @commonIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get commonIncome;

  /// No description provided for @commonExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get commonExpense;

  /// No description provided for @commonTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get commonTransfer;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get commonCategory;

  /// No description provided for @commonWallet.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get commonWallet;

  /// No description provided for @commonTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get commonTags;

  /// No description provided for @commonSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get commonSystem;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get authLoginFailed;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLogIn;

  /// No description provided for @authSetServer.
  ///
  /// In en, this message translates to:
  /// **'Set server'**
  String get authSetServer;

  /// No description provided for @authNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'The name must be at least {min} characters'**
  String authNameMinLength(int min);

  /// No description provided for @authCheckingServer.
  ///
  /// In en, this message translates to:
  /// **'Checking the server…'**
  String get authCheckingServer;

  /// No description provided for @authServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server isn\'t answering.'**
  String get authServerUnreachable;

  /// No description provided for @authRetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the server connection again'**
  String get authRetrySubtitle;

  /// No description provided for @authUseServerData.
  ///
  /// In en, this message translates to:
  /// **'Use the server\'s data'**
  String get authUseServerData;

  /// No description provided for @authUseServerDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads {count, plural, =1 {1 transaction} other {{count} transactions}} to this phone'**
  String authUseServerDataSubtitle(int count);

  /// No description provided for @authUploadDeviceData.
  ///
  /// In en, this message translates to:
  /// **'Upload the phone\'s'**
  String get authUploadDeviceData;

  /// No description provided for @authUploadDeviceDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sends {count, plural, =1 {1 transaction} other {{count} transactions}} to the server'**
  String authUploadDeviceDataSubtitle(int count);

  /// No description provided for @authRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get authRestoreBackup;

  /// No description provided for @authRestoreBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From a JSON file, then uploads it to the server'**
  String get authRestoreBackupSubtitle;

  /// No description provided for @authContinueWithoutSync.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get authContinueWithoutSync;

  /// No description provided for @authContinueWithoutSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leaves the phone and the server as they are'**
  String get authContinueWithoutSyncSubtitle;

  /// No description provided for @authActionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get authActionDownload;

  /// No description provided for @authActionUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get authActionUpload;

  /// No description provided for @authActionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get authActionRestore;

  /// No description provided for @authActionFailed.
  ///
  /// In en, this message translates to:
  /// **'{action} failed: {error}'**
  String authActionFailed(String action, String error);

  /// No description provided for @authProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get authProfileTitle;

  /// No description provided for @authUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get authUser;

  /// No description provided for @authAvatarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated'**
  String get authAvatarUpdated;

  /// No description provided for @authAvatarSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving image: {error}'**
  String authAvatarSaveError(String error);

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get authNavDashboard;

  /// No description provided for @authNavHistory.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get authNavHistory;

  /// No description provided for @authNavStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get authNavStats;

  /// No description provided for @authNavSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get authNavSettings;

  /// No description provided for @dashConnectivityIssue.
  ///
  /// In en, this message translates to:
  /// **'Connectivity Issue'**
  String get dashConnectivityIssue;

  /// No description provided for @dashConnectivityMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the server. Please check your connection.'**
  String get dashConnectivityMessage;

  /// No description provided for @dashSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync Failed'**
  String get dashSyncFailed;

  /// No description provided for @dashNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts found'**
  String get dashNoAccounts;

  /// No description provided for @dashErrorCalculatingStats.
  ///
  /// In en, this message translates to:
  /// **'Error calculating stats'**
  String get dashErrorCalculatingStats;

  /// No description provided for @dashSetUpBudgets.
  ///
  /// In en, this message translates to:
  /// **'Set up budgets'**
  String get dashSetUpBudgets;

  /// No description provided for @dashSetUpBudgetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track category spending each month'**
  String get dashSetUpBudgetsSubtitle;

  /// No description provided for @dashMonthlyBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get dashMonthlyBudgetLabel;

  /// No description provided for @dashCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get dashCategoriesLabel;

  /// No description provided for @dashNoSpendYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent yet'**
  String get dashNoSpendYet;

  /// No description provided for @dashTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get dashTotalBalance;

  /// No description provided for @dashTrend30d.
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get dashTrend30d;

  /// No description provided for @dashWalletsLabel.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get dashWalletsLabel;

  /// No description provided for @dashWalletsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load accounts'**
  String get dashWalletsLoadError;

  /// No description provided for @dashNoWallets.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get dashNoWallets;

  /// No description provided for @dashWalletsMore.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String dashWalletsMore(int count);

  /// No description provided for @dashStatIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get dashStatIn;

  /// No description provided for @dashStatOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get dashStatOut;

  /// No description provided for @dashStatNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get dashStatNet;

  /// No description provided for @dashStillOwedLabel.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get dashStillOwedLabel;

  /// No description provided for @dashPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String dashPerMonth(String amount);

  /// No description provided for @dashPlansLabel.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get dashPlansLabel;

  /// No description provided for @dashMorePlans.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String dashMorePlans(int count);

  /// No description provided for @dashNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next {date}'**
  String dashNextDue(String date);

  /// No description provided for @dashRecentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get dashRecentLabel;

  /// No description provided for @dashLastCount.
  ///
  /// In en, this message translates to:
  /// **'Last {count}'**
  String dashLastCount(int count);

  /// No description provided for @dashAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dashAllLabel;

  /// No description provided for @dashNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get dashNoTransactions;

  /// No description provided for @dashYesterdayShort.
  ///
  /// In en, this message translates to:
  /// **'YDA'**
  String get dashYesterdayShort;

  /// No description provided for @dashDaysAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{days}D'**
  String dashDaysAgoShort(int days);

  /// No description provided for @dashToReceive.
  ///
  /// In en, this message translates to:
  /// **'To receive'**
  String get dashToReceive;

  /// No description provided for @dashOwedReceived.
  ///
  /// In en, this message translates to:
  /// **'{owed} owed · {received} received'**
  String dashOwedReceived(String owed, String received);

  /// No description provided for @dashOpenToReceive.
  ///
  /// In en, this message translates to:
  /// **'Open {title}, {amount} to receive'**
  String dashOpenToReceive(String title, String amount);

  /// No description provided for @budgetScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetScreenTitle;

  /// No description provided for @budgetTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked'**
  String get budgetTracked;

  /// No description provided for @budgetUntracked.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get budgetUntracked;

  /// No description provided for @budgetNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No expense categories'**
  String get budgetNoCategories;

  /// No description provided for @budgetEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add expense categories first to start tracking budgets.'**
  String get budgetEmptyHint;

  /// No description provided for @budgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Budget updated'**
  String get budgetUpdated;

  /// No description provided for @budgetSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving budget: {error}'**
  String budgetSaveError(String error);

  /// No description provided for @budgetMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetMonthlyLimit;

  /// No description provided for @budgetEnterLimit.
  ///
  /// In en, this message translates to:
  /// **'Enter limit'**
  String get budgetEnterLimit;

  /// No description provided for @budgetMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Must be positive'**
  String get budgetMustBePositive;

  /// No description provided for @budgetClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get budgetClear;

  /// No description provided for @budgetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get budgetUpdate;

  /// No description provided for @budgetCleared.
  ///
  /// In en, this message translates to:
  /// **'Budget cleared'**
  String get budgetCleared;

  /// No description provided for @budgetUsage.
  ///
  /// In en, this message translates to:
  /// **'Used, {month}'**
  String budgetUsage(String month);

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetPaceAhead.
  ///
  /// In en, this message translates to:
  /// **'{amount} ahead of pace.'**
  String budgetPaceAhead(String amount);

  /// No description provided for @budgetPaceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under pace.'**
  String get budgetPaceUnder;

  /// No description provided for @budgetOverDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{You have used up the budget with 1 day still ahead.} other{You have used up the budget with {days} days still ahead.}}'**
  String budgetOverDaysLeft(int days);

  /// No description provided for @budgetOverLastDay.
  ///
  /// In en, this message translates to:
  /// **'You have used up the budget, and today is the last day of the month.'**
  String get budgetOverLastDay;

  /// No description provided for @budgetInstallments.
  ///
  /// In en, this message translates to:
  /// **'Installment payments'**
  String get budgetInstallments;

  /// No description provided for @budgetSortByName.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get budgetSortByName;

  /// No description provided for @budgetSortByUse.
  ///
  /// In en, this message translates to:
  /// **'Sort by use'**
  String get budgetSortByUse;

  /// No description provided for @budgetNoLimits.
  ///
  /// In en, this message translates to:
  /// **'No limits yet'**
  String get budgetNoLimits;

  /// No description provided for @budgetNoLimitsHint.
  ///
  /// In en, this message translates to:
  /// **'Give a category a monthly limit and its spending is tracked here.'**
  String get budgetNoLimitsHint;

  /// No description provided for @budgetSpentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'You have already spent {amount} in {month}.'**
  String budgetSpentThisMonth(String amount, String month);

  /// No description provided for @budgetNothingSpent.
  ///
  /// In en, this message translates to:
  /// **'You have not spent anything in {month} yet.'**
  String budgetNothingSpent(String month);

  /// No description provided for @instScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get instScreenTitle;

  /// No description provided for @instActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get instActive;

  /// No description provided for @instSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get instSettled;

  /// No description provided for @instStillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get instStillOwed;

  /// No description provided for @instMonthlyActive.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month, {count, plural, =1{1 active plan} other{{count} active plans}}.'**
  String instMonthlyActive(String amount, int count);

  /// No description provided for @instDeletePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete plan?'**
  String get instDeletePlanTitle;

  /// No description provided for @instDeletePlanBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed. Linked transactions stay in the ledger.'**
  String instDeletePlanBody(String name);

  /// No description provided for @instPerMo.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String instPerMo(String amount);

  /// No description provided for @instSettledLabel.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get instSettledLabel;

  /// No description provided for @instNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get instNoPlans;

  /// No description provided for @instEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add a purchase you are paying in monthly installments and this tracks what you still owe.'**
  String get instEmptyHint;

  /// No description provided for @instAddPlan.
  ///
  /// In en, this message translates to:
  /// **'Add a plan'**
  String get instAddPlan;

  /// No description provided for @instSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving plan: {error}'**
  String instSaveError(String error);

  /// No description provided for @instNewPlan.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get instNewPlan;

  /// No description provided for @instEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get instEditPlan;

  /// No description provided for @instWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What is it for'**
  String get instWhatFor;

  /// No description provided for @instRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get instRequired;

  /// No description provided for @instTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get instTotal;

  /// No description provided for @instInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get instInvalid;

  /// No description provided for @instMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Must be positive'**
  String get instMustBePositive;

  /// No description provided for @instAtLeast1.
  ///
  /// In en, this message translates to:
  /// **'At least 1'**
  String get instAtLeast1;

  /// No description provided for @instAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most {max}'**
  String instAtMost(int max);

  /// No description provided for @instFewer.
  ///
  /// In en, this message translates to:
  /// **'One installment fewer'**
  String get instFewer;

  /// No description provided for @instMore.
  ///
  /// In en, this message translates to:
  /// **'One installment more'**
  String get instMore;

  /// No description provided for @instRatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get instRatesLabel;

  /// No description provided for @instPerRateHint.
  ///
  /// In en, this message translates to:
  /// **'Monthly installment appears here'**
  String get instPerRateHint;

  /// No description provided for @instFirstRateOn.
  ///
  /// In en, this message translates to:
  /// **'First installment on'**
  String get instFirstRateOn;

  /// No description provided for @instCategoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get instCategoryOptional;

  /// No description provided for @instWalletOptional.
  ///
  /// In en, this message translates to:
  /// **'Account (optional)'**
  String get instWalletOptional;

  /// No description provided for @instUpdatePlan.
  ///
  /// In en, this message translates to:
  /// **'Update plan'**
  String get instUpdatePlan;

  /// No description provided for @instAllAccounted.
  ///
  /// In en, this message translates to:
  /// **'Every installment due so far is accounted for.'**
  String get instAllAccounted;

  /// No description provided for @instUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get instUnlink;

  /// No description provided for @instNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No unlinked expenses to attach.'**
  String get instNoCandidates;

  /// No description provided for @instAttachPayment.
  ///
  /// In en, this message translates to:
  /// **'Attach a payment'**
  String get instAttachPayment;

  /// No description provided for @instPaidLinked.
  ///
  /// In en, this message translates to:
  /// **'{paid}/{total} paid, {linked} linked'**
  String instPaidLinked(int paid, int total, int linked);

  /// No description provided for @instRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String instRemaining(String amount);

  /// No description provided for @instNextRate.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}'**
  String instNextRate(String amount, String date, String elide);

  /// No description provided for @instMonthlyRate.
  ///
  /// In en, this message translates to:
  /// **'Monthly installment'**
  String get instMonthlyRate;

  /// No description provided for @instPreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 installment} other{{count} installments}} of {amount}, the last in {month}.'**
  String instPreview(int count, String amount, String month);

  /// No description provided for @instRateSuffix.
  ///
  /// In en, this message translates to:
  /// **', {amount} each'**
  String instRateSuffix(String amount);

  /// No description provided for @instLinkedPayments.
  ///
  /// In en, this message translates to:
  /// **'Linked payments'**
  String get instLinkedPayments;

  /// No description provided for @instLinkedOf.
  ///
  /// In en, this message translates to:
  /// **'{linked} of {due}'**
  String instLinkedOf(int linked, int due);

  /// No description provided for @instMissing.
  ///
  /// In en, this message translates to:
  /// **'{missing, plural, =1{1 installment that fell due has no transaction.} other{{missing} installments that fell due have no transaction.}}'**
  String instMissing(int missing);

  /// No description provided for @pivaTitle.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA'**
  String get pivaTitle;

  /// No description provided for @pivaSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Regime forfettario: income, tax and contributions'**
  String get pivaSettingsSubtitle;

  /// No description provided for @pivaEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Set up your Partita IVA to see your compensi, the estimate of tax and contributions, and your deadlines. You need the ATECO code, the year you opened and the fund.'**
  String get pivaEmptyHint;

  /// No description provided for @pivaTileAverage.
  ///
  /// In en, this message translates to:
  /// **'Average a month'**
  String get pivaTileAverage;

  /// No description provided for @pivaTilePayments.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get pivaTilePayments;

  /// No description provided for @pivaTileBest.
  ///
  /// In en, this message translates to:
  /// **'Best month'**
  String get pivaTileBest;

  /// No description provided for @pivaNoIncome.
  ///
  /// In en, this message translates to:
  /// **'No incassi in {year} yet.'**
  String pivaNoIncome(String year);

  /// No description provided for @pivaNoIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Income filed under {categories} shows up here.'**
  String pivaNoIncomeHint(String categories);

  /// No description provided for @pivaNoIncomeNoCategories.
  ///
  /// In en, this message translates to:
  /// **'Pick the income categories in your profile and they show up here.'**
  String get pivaNoIncomeNoCategories;

  /// No description provided for @pivaReconIntegrativo.
  ///
  /// In en, this message translates to:
  /// **'Contributo integrativo, to remit'**
  String get pivaReconIntegrativo;

  /// No description provided for @pivaReconBank.
  ///
  /// In en, this message translates to:
  /// **'Incassi at the bank'**
  String get pivaReconBank;

  /// No description provided for @pivaEstimateFoot.
  ///
  /// In en, this message translates to:
  /// **'An estimate from the income in the ledger. Your accountant\'s figures replace it.'**
  String get pivaEstimateFoot;

  /// No description provided for @pivaChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Compensi by month in {year}, {total} in total, against {prior}'**
  String pivaChartSemantics(String year, String total, String prior);

  /// No description provided for @pivaProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get pivaProfileEdit;

  /// No description provided for @pivaProfileAtecoLabel.
  ///
  /// In en, this message translates to:
  /// **'ATECO code'**
  String get pivaProfileAtecoLabel;

  /// No description provided for @pivaProfileAtecoNote.
  ///
  /// In en, this message translates to:
  /// **'The code is read as ATECO 2007. The coefficient stays editable.'**
  String get pivaProfileAtecoNote;

  /// No description provided for @pivaProfileMinisterialGroup.
  ///
  /// In en, this message translates to:
  /// **'Ministerial group: {pct}%'**
  String pivaProfileMinisterialGroup(String pct);

  /// No description provided for @pivaProfileUseIt.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get pivaProfileUseIt;

  /// No description provided for @pivaProfileNoGroup.
  ///
  /// In en, this message translates to:
  /// **'No ministerial group for this code — enter the coefficient by hand.'**
  String get pivaProfileNoGroup;

  /// No description provided for @pivaProfileStartYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Opened in'**
  String get pivaProfileStartYearLabel;

  /// No description provided for @pivaProfileStartupRate.
  ///
  /// In en, this message translates to:
  /// **'5% rate'**
  String get pivaProfileStartupRate;

  /// No description provided for @pivaProfileFundLabel.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get pivaProfileFundLabel;

  /// No description provided for @pivaProfileFundNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Fund name'**
  String get pivaProfileFundNameLabel;

  /// No description provided for @pivaProfileOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get pivaProfileOptional;

  /// No description provided for @pivaProfileIntegrativoNote.
  ///
  /// In en, this message translates to:
  /// **'Incassi are taken to include the contributo integrativo, which is carved out and shown as an amount to remit.'**
  String get pivaProfileIntegrativoNote;

  /// No description provided for @pivaProfileIncomeCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories that count as incassi'**
  String get pivaProfileIncomeCategoriesLabel;

  /// No description provided for @pivaProfileNoIncomeCategories.
  ///
  /// In en, this message translates to:
  /// **'No income categories yet — add one in Settings.'**
  String get pivaProfileNoIncomeCategories;

  /// No description provided for @pivaProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get pivaProfileSave;

  /// No description provided for @pivaProfileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving profile: {error}'**
  String pivaProfileSaveError(String error);

  /// No description provided for @pivaProfileSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up the profile'**
  String get pivaProfileSetUp;

  /// No description provided for @pivaProfileErrAteco.
  ///
  /// In en, this message translates to:
  /// **'Enter the ATECO code as digits and dots, like 62.01.00.'**
  String get pivaProfileErrAteco;

  /// No description provided for @pivaProfileErrCoefficient.
  ///
  /// In en, this message translates to:
  /// **'Enter the coefficiente di redditività as a percentage, up to 100.'**
  String get pivaProfileErrCoefficient;

  /// No description provided for @pivaProfileErrStartYear.
  ///
  /// In en, this message translates to:
  /// **'Enter the year the partita IVA was opened.'**
  String get pivaProfileErrStartYear;

  /// No description provided for @pivaProfileErrFund.
  ///
  /// In en, this message translates to:
  /// **'Pick a fund.'**
  String get pivaProfileErrFund;

  /// No description provided for @pivaProfileErrSubjective.
  ///
  /// In en, this message translates to:
  /// **'Enter the contributo soggettivo as a percentage, up to 100.'**
  String get pivaProfileErrSubjective;

  /// No description provided for @pivaProfileErrIntegrative.
  ///
  /// In en, this message translates to:
  /// **'Enter the contributo integrativo as a percentage, up to 100.'**
  String get pivaProfileErrIntegrative;

  /// No description provided for @pivaProfileErrMinimums.
  ///
  /// In en, this message translates to:
  /// **'Enter the minimum contributions as amounts, like 1234.56.'**
  String get pivaProfileErrMinimums;

  /// No description provided for @pivaProfileErrCategories.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one income category.'**
  String get pivaProfileErrCategories;

  /// No description provided for @pivaDlTitle.
  ///
  /// In en, this message translates to:
  /// **'Deadlines'**
  String get pivaDlTitle;

  /// No description provided for @pivaDlAdd.
  ///
  /// In en, this message translates to:
  /// **'Add deadline'**
  String get pivaDlAdd;

  /// No description provided for @pivaDlCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 deadline} other {{count} deadlines}}'**
  String pivaDlCount(int count);

  /// No description provided for @pivaDlOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get pivaDlOverdue;

  /// No description provided for @pivaDlNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get pivaDlNotRecorded;

  /// No description provided for @pivaDlNext.
  ///
  /// In en, this message translates to:
  /// **'Next deadline'**
  String get pivaDlNext;

  /// No description provided for @pivaDlNothingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'nothing upcoming'**
  String get pivaDlNothingUpcoming;

  /// No description provided for @pivaDlGroupUnrecorded.
  ///
  /// In en, this message translates to:
  /// **'Past, not recorded'**
  String get pivaDlGroupUnrecorded;

  /// No description provided for @pivaDlGroupPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pivaDlGroupPaid;

  /// No description provided for @pivaDlPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String pivaDlPaidOn(String date);

  /// No description provided for @pivaDlNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get pivaDlNoDate;

  /// No description provided for @pivaDlTypePassThrough.
  ///
  /// In en, this message translates to:
  /// **'Integrativo · pass-through, not deductible'**
  String get pivaDlTypePassThrough;

  /// No description provided for @pivaDlMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get pivaDlMarkPaid;

  /// No description provided for @pivaDlEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deadlines yet. They appear once your ledger has income in the categories of your profile.'**
  String get pivaDlEmpty;

  /// No description provided for @pivaDlNew.
  ///
  /// In en, this message translates to:
  /// **'New deadline'**
  String get pivaDlNew;

  /// No description provided for @pivaDlEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit deadline'**
  String get pivaDlEdit;

  /// No description provided for @pivaDlKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get pivaDlKind;

  /// No description provided for @pivaDlLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get pivaDlLabel;

  /// No description provided for @pivaDlLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Rata rottamazione, bollo…'**
  String get pivaDlLabelHint;

  /// No description provided for @pivaDlDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get pivaDlDueOn;

  /// No description provided for @pivaDlPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pivaDlPickDate;

  /// No description provided for @pivaDlNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get pivaDlNote;

  /// No description provided for @pivaDlPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pivaDlPaid;

  /// No description provided for @pivaDlPaidOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get pivaDlPaidOnLabel;

  /// No description provided for @pivaDlErrAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, zero or more.'**
  String get pivaDlErrAmount;

  /// No description provided for @pivaDlErrDue.
  ///
  /// In en, this message translates to:
  /// **'Pick the due date.'**
  String get pivaDlErrDue;

  /// No description provided for @pivaDlErrLabel.
  ///
  /// In en, this message translates to:
  /// **'Say what this deadline is.'**
  String get pivaDlErrLabel;

  /// No description provided for @pivaDlBackToEstimate.
  ///
  /// In en, this message translates to:
  /// **'Back to estimate'**
  String get pivaDlBackToEstimate;

  /// No description provided for @pivaDlRevertTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to the estimate?'**
  String get pivaDlRevertTitle;

  /// No description provided for @pivaDlRevertBody.
  ///
  /// In en, this message translates to:
  /// **'The amount and payment saved for \"{label}\" are removed and the estimate takes their place.'**
  String pivaDlRevertBody(String label);

  /// No description provided for @pivaDlDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this deadline?'**
  String get pivaDlDeleteTitle;

  /// No description provided for @pivaDlDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{label}\" is removed from the calendar.'**
  String pivaDlDeleteBody(String label);

  /// No description provided for @pivaDlSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the deadline. {error}'**
  String pivaDlSaveError(String error);

  /// No description provided for @pivaDlDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove the deadline. {error}'**
  String pivaDlDeleteError(String error);

  /// No description provided for @pivaRemTitleDays.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA · due in {days} days'**
  String pivaRemTitleDays(int days);

  /// No description provided for @pivaRemTitleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA · due tomorrow'**
  String get pivaRemTitleTomorrow;

  /// No description provided for @pivaRemTitleToday.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA · due today'**
  String get pivaRemTitleToday;

  /// No description provided for @pivaRemBody.
  ///
  /// In en, this message translates to:
  /// **'{label} · {date} · {amount}'**
  String pivaRemBody(String label, String date, String amount);

  /// No description provided for @pivaRemBodyEstimate.
  ///
  /// In en, this message translates to:
  /// **'{label} · {date} · about {amount} (estimate)'**
  String pivaRemBodyEstimate(String label, String date, String amount);

  /// No description provided for @pivaRemSummary.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA deadlines'**
  String get pivaRemSummary;

  /// No description provided for @pivaRemSwitch.
  ///
  /// In en, this message translates to:
  /// **'Partita IVA deadlines'**
  String get pivaRemSwitch;

  /// No description provided for @pivaRemSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'30, 7 and 1 day before and on the day, at 9:00'**
  String get pivaRemSwitchSubtitle;

  /// No description provided for @pivaRemNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Set up the Partita IVA profile first'**
  String get pivaRemNoProfile;

  /// No description provided for @pivaRemMasterOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on push notifications first'**
  String get pivaRemMasterOff;

  /// No description provided for @pivaRemBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked by the system'**
  String get pivaRemBlocked;

  /// No description provided for @pivaDeclBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'The ledger doesn\'t cover all of {year}'**
  String pivaDeclBannerTitle(String year);

  /// No description provided for @pivaDeclBannerStart.
  ///
  /// In en, this message translates to:
  /// **'It starts on {date}. The saldo {year} and the acconti {next} rest on what you collected that year.'**
  String pivaDeclBannerStart(String date, String year, String next);

  /// No description provided for @pivaDeclBannerEmpty.
  ///
  /// In en, this message translates to:
  /// **'It has no transactions yet. The saldo {year} and the acconti {next} rest on what you collected that year.'**
  String pivaDeclBannerEmpty(String year, String next);

  /// No description provided for @pivaDeclared.
  ///
  /// In en, this message translates to:
  /// **'declared'**
  String get pivaDeclared;

  /// No description provided for @pivaDeclFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Collected in {year} (€)'**
  String pivaDeclFieldLabel(String year);

  /// No description provided for @pivaDeclFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Gross, as banked. Empty: read from the ledger.'**
  String get pivaDeclFieldNote;

  /// No description provided for @pivaDeclFieldNoteCassa.
  ///
  /// In en, this message translates to:
  /// **'Gross, as banked, contributo integrativo included. Empty: read from the ledger.'**
  String get pivaDeclFieldNoteCassa;

  /// No description provided for @pivaDeclFieldError.
  ///
  /// In en, this message translates to:
  /// **'Enter what you collected in {year} as an amount, like 41600.'**
  String pivaDeclFieldError(String year);

  /// No description provided for @pivaDeclPrior.
  ///
  /// In en, this message translates to:
  /// **'{year} declared: {amount}'**
  String pivaDeclPrior(String year, String amount);

  /// No description provided for @pivaDeclChartNote.
  ///
  /// In en, this message translates to:
  /// **'{year} was declared as one yearly figure — {gross} collected, {total} compensi. There are no months to draw.'**
  String pivaDeclChartNote(String year, String gross, String total);

  /// No description provided for @pivaDeclChartPriorNote.
  ///
  /// In en, this message translates to:
  /// **'{year}: declared as a yearly total, no months to compare'**
  String pivaDeclChartPriorNote(String year);

  /// No description provided for @pivaDeclChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Compensi by month in {year}, {total} in total'**
  String pivaDeclChartSemantics(String year, String total);

  /// No description provided for @pivaDeclEstimateFoot.
  ///
  /// In en, this message translates to:
  /// **'Compensi {year} from the figure you declared. Your accountant\'s figures replace the estimate, deadline by deadline.'**
  String pivaDeclEstimateFoot(String year);

  /// No description provided for @pivaTabEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get pivaTabEstimate;

  /// No description provided for @pivaNextLine.
  ///
  /// In en, this message translates to:
  /// **'{date}, {when}.'**
  String pivaNextLine(String date, String when);

  /// No description provided for @pivaWhen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{tomorrow} other{in {count} days}}'**
  String pivaWhen(int count);

  /// No description provided for @pivaRulerToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get pivaRulerToday;

  /// No description provided for @pivaTileBy.
  ///
  /// In en, this message translates to:
  /// **'By {month}'**
  String pivaTileBy(String month);

  /// No description provided for @pivaDlNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get pivaDlNone;

  /// No description provided for @pivaDlPastCount.
  ///
  /// In en, this message translates to:
  /// **'{count} past'**
  String pivaDlPastCount(int count);

  /// No description provided for @pivaThenIn.
  ///
  /// In en, this message translates to:
  /// **'Then, in {year}'**
  String pivaThenIn(String year);

  /// No description provided for @pivaItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String pivaItems(int count);

  /// No description provided for @pivaKindEstimate.
  ///
  /// In en, this message translates to:
  /// **'estimate'**
  String get pivaKindEstimate;

  /// No description provided for @pivaKindOfficial.
  ///
  /// In en, this message translates to:
  /// **'official'**
  String get pivaKindOfficial;

  /// No description provided for @pivaAllDeadlines.
  ///
  /// In en, this message translates to:
  /// **'All deadlines'**
  String get pivaAllDeadlines;

  /// No description provided for @pivaDlGroupDue.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get pivaDlGroupDue;

  /// No description provided for @pivaDlPassThrough.
  ///
  /// In en, this message translates to:
  /// **'pass-through'**
  String get pivaDlPassThrough;

  /// No description provided for @pivaDlMarkedPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid.'**
  String get pivaDlMarkedPaid;

  /// No description provided for @pivaPctUp.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than {year}{same, select, yes{, at the same date} other{}}.'**
  String pivaPctUp(int percent, String year, String article, String same);

  /// No description provided for @pivaPctDown.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than {year}{same, select, yes{, at the same date} other{}}.'**
  String pivaPctDown(int percent, String year, String article, String same);

  /// No description provided for @pivaPctFlat.
  ///
  /// In en, this message translates to:
  /// **'The same as {year}{same, select, yes{, at the same date} other{}}.'**
  String pivaPctFlat(String year, String same);

  /// No description provided for @pivaPctNew.
  ///
  /// In en, this message translates to:
  /// **'New: nothing was collected in {year}.'**
  String pivaPctNew(String year);

  /// No description provided for @pivaLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat-rate limit'**
  String get pivaLimitTitle;

  /// No description provided for @pivaLimitLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String pivaLimitLeft(String amount);

  /// No description provided for @pivaLimitOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String pivaLimitOver(String amount);

  /// No description provided for @pivaLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Over {limit} you leave the regime the year after, over {exit} at once.'**
  String pivaLimitNote(String limit, String exit);

  /// No description provided for @pivaNetEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated net {year}'**
  String pivaNetEstimated(String year);

  /// No description provided for @pivaNetProvisional.
  ///
  /// In en, this message translates to:
  /// **'Estimated net {year}, provisional'**
  String pivaNetProvisional(String year);

  /// No description provided for @pivaKeepPct.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your compensi stays with you.'**
  String pivaKeepPct(int percent, String article);

  /// No description provided for @pivaStay.
  ///
  /// In en, this message translates to:
  /// **'You keep'**
  String get pivaStay;

  /// No description provided for @pivaStepTitle.
  ///
  /// In en, this message translates to:
  /// **'The tax, step by step'**
  String get pivaStepTitle;

  /// No description provided for @pivaDeclBannerLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing a figure'**
  String get pivaDeclBannerLabel;

  /// No description provided for @pivaDeclWrite.
  ///
  /// In en, this message translates to:
  /// **'Write what you collected in {year}'**
  String pivaDeclWrite(String year);

  /// No description provided for @pivaDeclUseLedger.
  ///
  /// In en, this message translates to:
  /// **'Use the ledger, {amount}'**
  String pivaDeclUseLedger(String amount);

  /// No description provided for @pivaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you in the flat-rate regime?'**
  String get pivaEmptyTitle;

  /// No description provided for @importSelectWalletError.
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get importSelectWalletError;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Successfully imported 1 transaction} other {Successfully imported {count} transactions}}'**
  String importSuccess(int count);

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Error importing: {error}'**
  String importError(String error);

  /// No description provided for @importSelectWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get importSelectWalletTitle;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get importPreviewTitle;

  /// No description provided for @importToWallet.
  ///
  /// In en, this message translates to:
  /// **'Import to account'**
  String get importToWallet;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get importConfirm;

  /// No description provided for @importFoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Found in the file'**
  String get importFoundLabel;

  /// No description provided for @importCaptionQif.
  ///
  /// In en, this message translates to:
  /// **'Total {total}. Swipe a row to take it off.'**
  String importCaptionQif(String total);

  /// No description provided for @importCaptionStatement.
  ///
  /// In en, this message translates to:
  /// **'Total {total}. The new ones land in To review.'**
  String importCaptionStatement(String total);

  /// No description provided for @chartNoDataYear.
  ///
  /// In en, this message translates to:
  /// **'No data available for this year'**
  String get chartNoDataYear;

  /// No description provided for @chartWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W{week}'**
  String chartWeekShort(int week);

  /// No description provided for @uiSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get uiSelectCategory;

  /// No description provided for @uiNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get uiNoCategories;

  /// No description provided for @uiSelectWallet.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get uiSelectWallet;

  /// No description provided for @uiAllWallets.
  ///
  /// In en, this message translates to:
  /// **'All Accounts'**
  String get uiAllWallets;

  /// No description provided for @notifBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup completed successfully.'**
  String get notifBackupDone;

  /// No description provided for @notifBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup failed. Check settings.'**
  String get notifBackupFailed;

  /// No description provided for @notifBudgetAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Alert'**
  String get notifBudgetAlertTitle;

  /// No description provided for @notifBudgetReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your budget for {category}!'**
  String notifBudgetReached(String category);

  /// No description provided for @notifBudgetUsedPct.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used {percent}% of your {category} budget.'**
  String notifBudgetUsedPct(String percent, String category);

  /// No description provided for @notifDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your expenses'**
  String get notifDailyTitle;

  /// No description provided for @notifDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to log your spending for today!'**
  String get notifDailyBody;

  /// No description provided for @notifBackupProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup in progress...'**
  String get notifBackupProgressTitle;

  /// No description provided for @notifBackupSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Successful'**
  String get notifBackupSuccessTitle;

  /// No description provided for @notifBackupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Failed'**
  String get notifBackupFailedTitle;

  /// No description provided for @notifBackupProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Saving your data safely.'**
  String get notifBackupProgressBody;

  /// No description provided for @notifBackupSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your data has been backed up.'**
  String get notifBackupSuccessBody;

  /// No description provided for @notifBackupErrorBody.
  ///
  /// In en, this message translates to:
  /// **'There was an error during backup.'**
  String get notifBackupErrorBody;

  /// No description provided for @notifEmailIncome.
  ///
  /// In en, this message translates to:
  /// **'Credit to review'**
  String get notifEmailIncome;

  /// No description provided for @notifBankDraftsSummary.
  ///
  /// In en, this message translates to:
  /// **'Transactions to review'**
  String get notifBankDraftsSummary;

  /// No description provided for @notifEmailReview.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer to review'**
  String get notifEmailReview;

  /// No description provided for @notifEmailExpense.
  ///
  /// In en, this message translates to:
  /// **'Payment to review'**
  String get notifEmailExpense;

  /// No description provided for @setSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get setSettings;

  /// No description provided for @setAccount.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get setAccount;

  /// No description provided for @setProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get setProfile;

  /// No description provided for @setAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get setAppearance;

  /// No description provided for @setAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme and language'**
  String get setAppearanceSubtitle;

  /// No description provided for @setPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get setPreferences;

  /// No description provided for @setPreferencesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Currency, notifications'**
  String get setPreferencesSubtitle;

  /// No description provided for @setIntegrationsBackup.
  ///
  /// In en, this message translates to:
  /// **'Integrations & Backup'**
  String get setIntegrationsBackup;

  /// No description provided for @setIntegrationsBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Server, bank, backup'**
  String get setIntegrationsBackupSubtitle;

  /// No description provided for @setData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get setData;

  /// No description provided for @setAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get setAbout;

  /// No description provided for @setSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get setSourceCode;

  /// No description provided for @setSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get setSignOut;

  /// No description provided for @setImportQuicken.
  ///
  /// In en, this message translates to:
  /// **'Import from Quicken'**
  String get setImportQuicken;

  /// No description provided for @setImportQuickenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A .qif file'**
  String get setImportQuickenSubtitle;

  /// No description provided for @setSelectQifFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a .qif file'**
  String get setSelectQifFile;

  /// No description provided for @setLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setLanguage;

  /// No description provided for @setBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get setBrightness;

  /// No description provided for @setPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get setPreview;

  /// No description provided for @setPreviewFree.
  ///
  /// In en, this message translates to:
  /// **'free in {month}'**
  String setPreviewFree(String month);

  /// No description provided for @setThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get setThemeLight;

  /// No description provided for @setThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get setThemeDark;

  /// No description provided for @setAmoledBlack.
  ///
  /// In en, this message translates to:
  /// **'AMOLED black'**
  String get setAmoledBlack;

  /// No description provided for @setAmoledBlackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pure black background in dark mode'**
  String get setAmoledBlackSubtitle;

  /// No description provided for @setCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get setCategories;

  /// No description provided for @setTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get setTags;

  /// No description provided for @setWallets.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get setWallets;

  /// No description provided for @setNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get setNoCategories;

  /// No description provided for @setCreateFirstCategory.
  ///
  /// In en, this message translates to:
  /// **'Create your first category'**
  String get setCreateFirstCategory;

  /// No description provided for @setNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get setNoTags;

  /// No description provided for @setNoWallets.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get setNoWallets;

  /// No description provided for @setExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get setExpenses;

  /// No description provided for @setIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get setIncome;

  /// No description provided for @setRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get setRestoreDefaults;

  /// No description provided for @setRestoreDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults?'**
  String get setRestoreDefaultsTitle;

  /// No description provided for @setRestoreCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'This brings back default categories you deleted. Ones you renamed, and your own categories, are left as they are.'**
  String get setRestoreCategoriesBody;

  /// No description provided for @setRestoreTagsBody.
  ///
  /// In en, this message translates to:
  /// **'This brings back default tags you deleted. Ones you renamed, and your own tags, are left as they are.'**
  String get setRestoreTagsBody;

  /// No description provided for @setRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get setRestore;

  /// No description provided for @setRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace this phone\'s data?'**
  String get setRestoreConfirmTitle;

  /// No description provided for @setRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The backup replaces everything stored on this phone. This cannot be undone.'**
  String get setRestoreConfirmBody;

  /// No description provided for @setCategoriesRestored.
  ///
  /// In en, this message translates to:
  /// **'Default categories restored'**
  String get setCategoriesRestored;

  /// No description provided for @setTagsRestored.
  ///
  /// In en, this message translates to:
  /// **'Default tags restored'**
  String get setTagsRestored;

  /// No description provided for @setNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore'**
  String get setNothingToRestore;

  /// No description provided for @setDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get setDeleteCategoryTitle;

  /// No description provided for @setDeleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete tag?'**
  String get setDeleteTagTitle;

  /// No description provided for @setDeleteWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get setDeleteWalletTitle;

  /// No description provided for @setDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \'{name}\'?'**
  String setDeleteConfirmBody(String name);

  /// No description provided for @setDeleteWalletBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \'{name}\'? This won\'t delete transactions but they might become unassigned.'**
  String setDeleteWalletBody(String name);

  /// No description provided for @setErrorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String setErrorWithDetails(String error);

  /// No description provided for @setNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get setNewCategory;

  /// No description provided for @setEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get setEditCategory;

  /// No description provided for @setFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get setFieldName;

  /// No description provided for @setFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get setFieldDescription;

  /// No description provided for @setIconGroupCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get setIconGroupCommon;

  /// No description provided for @setIconGroupFoodDrink.
  ///
  /// In en, this message translates to:
  /// **'Food & Drink'**
  String get setIconGroupFoodDrink;

  /// No description provided for @setIconGroupTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get setIconGroupTransport;

  /// No description provided for @setIconGroupShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get setIconGroupShopping;

  /// No description provided for @setIconGroupEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get setIconGroupEntertainment;

  /// No description provided for @setIconGroupHealthPersonal.
  ///
  /// In en, this message translates to:
  /// **'Health & Personal'**
  String get setIconGroupHealthPersonal;

  /// No description provided for @setIconGroupHomeUtilities.
  ///
  /// In en, this message translates to:
  /// **'Home & Utilities'**
  String get setIconGroupHomeUtilities;

  /// No description provided for @setIconGroupWorkFinance.
  ///
  /// In en, this message translates to:
  /// **'Work & Finance'**
  String get setIconGroupWorkFinance;

  /// No description provided for @setIconGroupTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get setIconGroupTravel;

  /// No description provided for @setSaveCategory.
  ///
  /// In en, this message translates to:
  /// **'Save category'**
  String get setSaveCategory;

  /// No description provided for @setNewTag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get setNewTag;

  /// No description provided for @setEditTag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get setEditTag;

  /// No description provided for @setTagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get setTagName;

  /// No description provided for @setCreateTag.
  ///
  /// In en, this message translates to:
  /// **'Create tag'**
  String get setCreateTag;

  /// No description provided for @setUpdateTag.
  ///
  /// In en, this message translates to:
  /// **'Update tag'**
  String get setUpdateTag;

  /// No description provided for @setNewWallet.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get setNewWallet;

  /// No description provided for @setEditWallet.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get setEditWallet;

  /// No description provided for @setInitialAmount.
  ///
  /// In en, this message translates to:
  /// **'Initial amount'**
  String get setInitialAmount;

  /// No description provided for @setStartingDate.
  ///
  /// In en, this message translates to:
  /// **'Starting date'**
  String get setStartingDate;

  /// No description provided for @setAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get setAllTransactions;

  /// No description provided for @setSetAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get setSetAsDefault;

  /// No description provided for @setWalletSince.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String setWalletSince(String date);

  /// No description provided for @setGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get setGeneral;

  /// No description provided for @setCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get setCurrency;

  /// No description provided for @setSelectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get setSelectCurrency;

  /// No description provided for @setCurrencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get setCurrencyEur;

  /// No description provided for @setCurrencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get setCurrencyUsd;

  /// No description provided for @setCurrencyGbp.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get setCurrencyGbp;

  /// No description provided for @setCurrencyJpy.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get setCurrencyJpy;

  /// No description provided for @setNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get setNotifications;

  /// No description provided for @setFixPermissions.
  ///
  /// In en, this message translates to:
  /// **'Fix permissions'**
  String get setFixPermissions;

  /// No description provided for @setFixPermissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to enable notifications'**
  String get setFixPermissionsSubtitle;

  /// No description provided for @setProfileAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get setProfileAccount;

  /// No description provided for @setChangePicture.
  ///
  /// In en, this message translates to:
  /// **'Change picture'**
  String get setChangePicture;

  /// No description provided for @setNotifBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The phone is blocking them'**
  String get setNotifBlockedTitle;

  /// No description provided for @setNotifBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'No alert arrives until you give permission.'**
  String get setNotifBlockedBody;

  /// No description provided for @setNotifOnTitle.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get setNotifOnTitle;

  /// No description provided for @setNotifOnBody.
  ///
  /// In en, this message translates to:
  /// **'Alerts reach this phone.'**
  String get setNotifOnBody;

  /// No description provided for @setNotifOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get setNotifOffTitle;

  /// No description provided for @setNotifOffBody.
  ///
  /// In en, this message translates to:
  /// **'No alert arrives until you turn them on.'**
  String get setNotifOffBody;

  /// No description provided for @setSourceCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens on GitHub'**
  String get setSourceCodeSubtitle;

  /// No description provided for @setPivaNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get setPivaNotSet;

  /// No description provided for @setPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get setPushNotifications;

  /// No description provided for @setPushNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main system alerts'**
  String get setPushNotificationsSubtitle;

  /// No description provided for @setBudgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts'**
  String get setBudgetAlerts;

  /// No description provided for @setBudgetAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Limit thresholds'**
  String get setBudgetAlertsSubtitle;

  /// No description provided for @setDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get setDailyReminder;

  /// No description provided for @setDailyReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manual logging'**
  String get setDailyReminderSubtitle;

  /// No description provided for @setReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get setReminderTime;

  /// No description provided for @setIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get setIntegrations;

  /// No description provided for @setServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get setServer;

  /// No description provided for @setNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get setNotConfigured;

  /// No description provided for @setSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get setSyncNow;

  /// No description provided for @setPushEverything.
  ///
  /// In en, this message translates to:
  /// **'Push everything'**
  String get setPushEverything;

  /// No description provided for @setPullEverything.
  ///
  /// In en, this message translates to:
  /// **'Pull everything'**
  String get setPullEverything;

  /// No description provided for @setConfigureServerFirst.
  ///
  /// In en, this message translates to:
  /// **'Configure the server URL first'**
  String get setConfigureServerFirst;

  /// No description provided for @setSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String setSyncFailed(String error);

  /// No description provided for @setPbHost.
  ///
  /// In en, this message translates to:
  /// **'Host or IP'**
  String get setPbHost;

  /// No description provided for @setPbPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get setPbPort;

  /// No description provided for @setConnectDrive.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get setConnectDrive;

  /// No description provided for @setConnectDriveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup & restore'**
  String get setConnectDriveSubtitle;

  /// No description provided for @setDriveConnected.
  ///
  /// In en, this message translates to:
  /// **'Drive Connected'**
  String get setDriveConnected;

  /// No description provided for @setGoogleConnected.
  ///
  /// In en, this message translates to:
  /// **'Successfully connected to Google'**
  String get setGoogleConnected;

  /// No description provided for @setSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed: {error}'**
  String setSignInFailed(String error);

  /// No description provided for @setSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled'**
  String get setSignInCancelled;

  /// No description provided for @setBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup successful'**
  String get setBackupDone;

  /// No description provided for @setBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String setBackupFailed(String error);

  /// No description provided for @setNoBackups.
  ///
  /// In en, this message translates to:
  /// **'No backups found'**
  String get setNoBackups;

  /// No description provided for @setSelectBackup.
  ///
  /// In en, this message translates to:
  /// **'Select Backup'**
  String get setSelectBackup;

  /// No description provided for @setUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get setUnknown;

  /// No description provided for @setRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restore successful'**
  String get setRestoreDone;

  /// No description provided for @setRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String setRestoreFailed(String error);

  /// No description provided for @setSpreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get setSpreadsheet;

  /// No description provided for @setSheetsConfig.
  ///
  /// In en, this message translates to:
  /// **'Google Sheets Config'**
  String get setSheetsConfig;

  /// No description provided for @setSpreadsheetId.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet ID'**
  String get setSpreadsheetId;

  /// No description provided for @setSpreadsheetIdHint.
  ///
  /// In en, this message translates to:
  /// **'From the Google Sheets URL'**
  String get setSpreadsheetIdHint;

  /// No description provided for @setSheetName.
  ///
  /// In en, this message translates to:
  /// **'Sheet Name'**
  String get setSheetName;

  /// No description provided for @setSheetNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Spese'**
  String get setSheetNameHint;

  /// No description provided for @setNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get setNeverSynced;

  /// No description provided for @setSearchWindow.
  ///
  /// In en, this message translates to:
  /// **'Search window'**
  String get setSearchWindow;

  /// No description provided for @setDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 day} other {{count} days}}'**
  String setDaysCount(int count);

  /// No description provided for @setCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get setCustom;

  /// No description provided for @setDaysToScan.
  ///
  /// In en, this message translates to:
  /// **'Days to scan'**
  String get setDaysToScan;

  /// No description provided for @setDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get setDaysUnit;

  /// No description provided for @setNewDrafts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 new transaction to review} other {{count} new transactions to review}}'**
  String setNewDrafts(int count);

  /// No description provided for @setUnreadEmails.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 unrecognized email} other {{count} unrecognized emails}}'**
  String setUnreadEmails(int count);

  /// No description provided for @setNoNewTransactions.
  ///
  /// In en, this message translates to:
  /// **'No new transactions'**
  String get setNoNewTransactions;

  /// No description provided for @setEmailSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Email sync failed: {error}'**
  String setEmailSyncFailed(String error);

  /// No description provided for @setNotificationAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get setNotificationAccess;

  /// No description provided for @setNotificationAccessBody.
  ///
  /// In en, this message translates to:
  /// **'To read Revolut and PayPal notifications, Budgetti needs access to system notifications. Open settings?'**
  String get setNotificationAccessBody;

  /// No description provided for @setLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get setLater;

  /// No description provided for @setOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get setOpenSettings;

  /// No description provided for @setUnreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 unrecognized notification} other {{count} unrecognized notifications}}'**
  String setUnreadNotifications(int count);

  /// No description provided for @setNoNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get setNoNewNotifications;

  /// No description provided for @setNotificationAccessMissing.
  ///
  /// In en, this message translates to:
  /// **'Notification access not granted'**
  String get setNotificationAccessMissing;

  /// No description provided for @setNotificationReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Reading notifications failed: {error}'**
  String setNotificationReadFailed(String error);

  /// No description provided for @setCountToReview.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String setCountToReview(int count);

  /// No description provided for @setCountAlreadyPresent.
  ///
  /// In en, this message translates to:
  /// **'{count} already present'**
  String setCountAlreadyPresent(int count);

  /// No description provided for @setCountUnreadableRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 unreadable row} other {{count} unreadable rows}}'**
  String setCountUnreadableRows(int count);

  /// No description provided for @setNoTransactionsInFile.
  ///
  /// In en, this message translates to:
  /// **'No transactions found in the file'**
  String get setNoTransactionsInFile;

  /// No description provided for @setReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get setReview;

  /// No description provided for @setStatementImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Statement import failed: {error}'**
  String setStatementImportFailed(String error);

  /// No description provided for @setAutoBackupToggle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get setAutoBackupToggle;

  /// No description provided for @setLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get setLastBackup;

  /// No description provided for @setNeverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get setNeverBackedUp;

  /// No description provided for @setExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup (JSON)'**
  String get setExportBackup;

  /// No description provided for @setImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup (JSON)'**
  String get setImportBackup;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @statsError.
  ///
  /// In en, this message translates to:
  /// **'Error: {err}'**
  String statsError(String err);

  /// No description provided for @statsTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get statsTrends;

  /// No description provided for @statsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get statsCategories;

  /// No description provided for @statsNoTagsHint.
  ///
  /// In en, this message translates to:
  /// **'No tagged expenses in this period.'**
  String get statsNoTagsHint;

  /// No description provided for @statsTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get statsTransactions;

  /// No description provided for @statsNoTransactionsIn.
  ///
  /// In en, this message translates to:
  /// **'No transactions in {label}.'**
  String statsNoTransactionsIn(String label);

  /// No description provided for @statsScopeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statsScopeExpenses;

  /// No description provided for @statsScopeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get statsScopeIncome;

  /// No description provided for @statsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statsMonth;

  /// No description provided for @statsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsYear;

  /// No description provided for @statsPredicted.
  ///
  /// In en, this message translates to:
  /// **'Predicted'**
  String get statsPredicted;

  /// No description provided for @txAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get txAllTime;

  /// No description provided for @txAllWallets.
  ///
  /// In en, this message translates to:
  /// **'All Accounts'**
  String get txAllWallets;

  /// No description provided for @txAlreadyInAccount.
  ///
  /// In en, this message translates to:
  /// **'Already in the account'**
  String get txAlreadyInAccount;

  /// No description provided for @txApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get txApprove;

  /// No description provided for @txBetweenYourWallets.
  ///
  /// In en, this message translates to:
  /// **'Between your accounts'**
  String get txBetweenYourWallets;

  /// No description provided for @txCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get txCategories;

  /// No description provided for @txCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get txCredit;

  /// No description provided for @txDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get txDateRange;

  /// No description provided for @txDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get txDetails;

  /// No description provided for @txDestinationWallet.
  ///
  /// In en, this message translates to:
  /// **'Destination account'**
  String get txDestinationWallet;

  /// No description provided for @txEditExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get txEditExpense;

  /// No description provided for @txEditIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit income'**
  String get txEditIncome;

  /// No description provided for @txEditTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get txEditTransfer;

  /// No description provided for @txEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get txEmail;

  /// No description provided for @txEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get txEnterAmount;

  /// No description provided for @txEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get txEnterDescription;

  /// No description provided for @txEditAndApprove.
  ///
  /// In en, this message translates to:
  /// **'Edit and approve'**
  String get txEditAndApprove;

  /// No description provided for @txError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String txError(String error);

  /// No description provided for @txErrorLoadingAccounts.
  ///
  /// In en, this message translates to:
  /// **'Error loading accounts: {error}'**
  String txErrorLoadingAccounts(String error);

  /// No description provided for @txErrorLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Error loading categories: {error}'**
  String txErrorLoadingCategories(String error);

  /// No description provided for @txErrorLoadingTags.
  ///
  /// In en, this message translates to:
  /// **'Error loading tags: {error}'**
  String txErrorLoadingTags(String error);

  /// No description provided for @txExternalOutflow.
  ///
  /// In en, this message translates to:
  /// **'Money going out'**
  String get txExternalOutflow;

  /// No description provided for @txFilterByWallet.
  ///
  /// In en, this message translates to:
  /// **'Filter by Account'**
  String get txFilterByWallet;

  /// No description provided for @txFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get txFilters;

  /// No description provided for @txFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get txFrom;

  /// No description provided for @txFromEmail.
  ///
  /// In en, this message translates to:
  /// **'From the message'**
  String get txFromEmail;

  /// No description provided for @txIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get txIgnore;

  /// No description provided for @txInstallment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get txInstallment;

  /// No description provided for @txInstallmentOption.
  ///
  /// In en, this message translates to:
  /// **'{amount} × {count} · {paid} due so far'**
  String txInstallmentOption(String amount, int count, int paid);

  /// No description provided for @txShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get txShared;

  /// No description provided for @txSharedOthersOwe.
  ///
  /// In en, this message translates to:
  /// **'Shared — others owe'**
  String get txSharedOthersOwe;

  /// No description provided for @txNotShared.
  ///
  /// In en, this message translates to:
  /// **'Not shared'**
  String get txNotShared;

  /// No description provided for @txOthersOwe.
  ///
  /// In en, this message translates to:
  /// **'others owe {amount}'**
  String txOthersOwe(String amount);

  /// No description provided for @txSplitIn.
  ///
  /// In en, this message translates to:
  /// **'Split in'**
  String get txSplitIn;

  /// No description provided for @txOfWhichIOffer.
  ///
  /// In en, this message translates to:
  /// **'I offer'**
  String get txOfWhichIOffer;

  /// No description provided for @txAllAdvanced.
  ///
  /// In en, this message translates to:
  /// **'All advanced'**
  String get txAllAdvanced;

  /// No description provided for @txEnterAmountFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount first.'**
  String get txEnterAmountFirst;

  /// No description provided for @txShareInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter what the others owe as an amount, or leave it empty.'**
  String get txShareInvalid;

  /// No description provided for @txShareTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The others can\'t owe more than the whole expense.'**
  String get txShareTooMuch;

  /// No description provided for @txPaysBack.
  ///
  /// In en, this message translates to:
  /// **'Pays back'**
  String get txPaysBack;

  /// No description provided for @txNotAReimbursement.
  ///
  /// In en, this message translates to:
  /// **'Not a reimbursement'**
  String get txNotAReimbursement;

  /// No description provided for @txLinkedMissing.
  ///
  /// In en, this message translates to:
  /// **'Linked to an expense that is not there'**
  String get txLinkedMissing;

  /// No description provided for @txReimbursements.
  ///
  /// In en, this message translates to:
  /// **'Reimbursements'**
  String get txReimbursements;

  /// No description provided for @txAttachReimbursement.
  ///
  /// In en, this message translates to:
  /// **'Attach a reimbursement'**
  String get txAttachReimbursement;

  /// No description provided for @txAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get txAttach;

  /// No description provided for @txUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get txUnlink;

  /// No description provided for @txNoUnlinkedIncomes.
  ///
  /// In en, this message translates to:
  /// **'No unlinked incomes to attach.'**
  String get txNoUnlinkedIncomes;

  /// No description provided for @txToReceive.
  ///
  /// In en, this message translates to:
  /// **'{owed} to receive'**
  String txToReceive(String owed);

  /// No description provided for @txToReceiveReceived.
  ///
  /// In en, this message translates to:
  /// **'{owed} owed · {received} received'**
  String txToReceiveReceived(String owed, String received);

  /// No description provided for @txSettled.
  ///
  /// In en, this message translates to:
  /// **'settled'**
  String get txSettled;

  /// No description provided for @txReimbursementSurplus.
  ///
  /// In en, this message translates to:
  /// **'+{amount} reimbursement surplus'**
  String txReimbursementSurplus(String amount);

  /// No description provided for @txGiveUpRest.
  ///
  /// In en, this message translates to:
  /// **'Give up the rest'**
  String get txGiveUpRest;

  /// No description provided for @txGiveUpRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Give up the rest?'**
  String get txGiveUpRestTitle;

  /// No description provided for @txGiveUpRestBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} will not come back: it becomes part of your share of {title}.'**
  String txGiveUpRestBody(String amount, String title);

  /// No description provided for @txGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get txGiveUp;

  /// No description provided for @txPaysBackMarker.
  ///
  /// In en, this message translates to:
  /// **'pays back'**
  String get txPaysBackMarker;

  /// No description provided for @txPaysBackMissing.
  ///
  /// In en, this message translates to:
  /// **'pays back · expense missing'**
  String get txPaysBackMissing;

  /// No description provided for @txDueShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String txDueShort(String amount);

  /// No description provided for @txMoreShort.
  ///
  /// In en, this message translates to:
  /// **'+{amount} surplus'**
  String txMoreShort(String amount);

  /// No description provided for @txPaysBackShort.
  ///
  /// In en, this message translates to:
  /// **'← pays back'**
  String get txPaysBackShort;

  /// No description provided for @txPaysBackMissingShort.
  ///
  /// In en, this message translates to:
  /// **'← missing'**
  String get txPaysBackMissingShort;

  /// No description provided for @txInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get txInvalidAmount;

  /// No description provided for @txIsSameExpense.
  ///
  /// In en, this message translates to:
  /// **'Is this the same expense?'**
  String get txIsSameExpense;

  /// No description provided for @txMovements.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txMovements;

  /// No description provided for @txMovementUndecided.
  ///
  /// In en, this message translates to:
  /// **'Transaction — to decide'**
  String get txMovementUndecided;

  /// No description provided for @txNewExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get txNewExpense;

  /// No description provided for @txNewIncome.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get txNewIncome;

  /// No description provided for @txNewTransfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get txNewTransfer;

  /// No description provided for @txNoContent.
  ///
  /// In en, this message translates to:
  /// **'(no content)'**
  String get txNoContent;

  /// No description provided for @txNoDifferent.
  ///
  /// In en, this message translates to:
  /// **'No, it\'s different'**
  String get txNoDifferent;

  /// No description provided for @txNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get txNoResults;

  /// No description provided for @txNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or widen the filters and period'**
  String get txNoResultsHint;

  /// No description provided for @txNoTransactionsPeriod.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period'**
  String get txNoTransactionsPeriod;

  /// No description provided for @txNoTransactionsToReview.
  ///
  /// In en, this message translates to:
  /// **'No transactions to review'**
  String get txNoTransactionsToReview;

  /// No description provided for @txNoWalletSelected.
  ///
  /// In en, this message translates to:
  /// **'No account selected'**
  String get txNoWalletSelected;

  /// No description provided for @txNotARate.
  ///
  /// In en, this message translates to:
  /// **'Not an installment'**
  String get txNotARate;

  /// No description provided for @txNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get txNote;

  /// No description provided for @txNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What was this for?'**
  String get txNoteHint;

  /// No description provided for @txNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get txNotification;

  /// No description provided for @txNowLooksDuplicate.
  ///
  /// In en, this message translates to:
  /// **'It looks like a duplicate of a transaction already recorded — check it'**
  String get txNowLooksDuplicate;

  /// No description provided for @txOcrError.
  ///
  /// In en, this message translates to:
  /// **'OCR Error: {error}'**
  String txOcrError(String error);

  /// No description provided for @txPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get txPayment;

  /// No description provided for @txPossiblyAlreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'Possibly already recorded'**
  String get txPossiblyAlreadyRecorded;

  /// No description provided for @txPleaseSelectOtherWallet.
  ///
  /// In en, this message translates to:
  /// **'Please select a different destination account'**
  String get txPleaseSelectOtherWallet;

  /// No description provided for @txPleaseSelectWallet.
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get txPleaseSelectWallet;

  /// No description provided for @txReceiptScanned.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanned'**
  String get txReceiptScanned;

  /// No description provided for @txResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get txResetAll;

  /// No description provided for @txReviewBannerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 transaction to review} other {{count} transactions to review}}'**
  String txReviewBannerCount(int count);

  /// No description provided for @txReviewInbox.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get txReviewInbox;

  /// No description provided for @txScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get txScan;

  /// No description provided for @txSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get txSelect;

  /// No description provided for @txSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get txSelectCategory;

  /// No description provided for @txSelectDestination.
  ///
  /// In en, this message translates to:
  /// **'Select destination'**
  String get txSelectDestination;

  /// No description provided for @txSelectFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Select From Account'**
  String get txSelectFromAccount;

  /// No description provided for @txSelectFromWallet.
  ///
  /// In en, this message translates to:
  /// **'Select From Account'**
  String get txSelectFromWallet;

  /// No description provided for @txSelectSource.
  ///
  /// In en, this message translates to:
  /// **'Select source'**
  String get txSelectSource;

  /// No description provided for @txSelectToAccount.
  ///
  /// In en, this message translates to:
  /// **'Select To Account'**
  String get txSelectToAccount;

  /// No description provided for @txSelectToWallet.
  ///
  /// In en, this message translates to:
  /// **'Select To Account'**
  String get txSelectToWallet;

  /// No description provided for @txSelectWallet.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get txSelectWallet;

  /// No description provided for @txSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get txSearch;

  /// No description provided for @txSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get txSearchClear;

  /// No description provided for @txClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get txClearSelection;

  /// No description provided for @txSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get txSelectAll;

  /// No description provided for @txDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get txDeselectAll;

  /// No description provided for @txSepaUndecided.
  ///
  /// In en, this message translates to:
  /// **'SEPA transfer — to decide'**
  String get txSepaUndecided;

  /// No description provided for @txSourceWallet.
  ///
  /// In en, this message translates to:
  /// **'Source account'**
  String get txSourceWallet;

  /// No description provided for @txSwipeNext.
  ///
  /// In en, this message translates to:
  /// **'Swipe for next transaction'**
  String get txSwipeNext;

  /// No description provided for @txTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get txTo;

  /// No description provided for @txTransferDetails.
  ///
  /// In en, this message translates to:
  /// **'Transfer Details'**
  String get txTransferDetails;

  /// No description provided for @txTransactionAdded.
  ///
  /// In en, this message translates to:
  /// **'Transaction added'**
  String get txTransactionAdded;

  /// No description provided for @txTransactionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get txTransactionUpdated;

  /// No description provided for @txUnrecognizedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 unrecognized message} other {{count} unrecognized messages}}'**
  String txUnrecognizedCount(int count);

  /// No description provided for @txUnrecognizedMessages.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized messages'**
  String get txUnrecognizedMessages;

  /// No description provided for @txUnreadableMessage.
  ///
  /// In en, this message translates to:
  /// **'{kind} from {source} on {date} — couldn\'t read it'**
  String txUnreadableMessage(String kind, String source, String date);

  /// No description provided for @txTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get txTitleLabel;

  /// No description provided for @txUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get txUpdate;

  /// No description provided for @txWhatKindOfTransfer.
  ///
  /// In en, this message translates to:
  /// **'What kind of bank transfer is this?'**
  String get txWhatKindOfTransfer;

  /// No description provided for @txYesSame.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s the same'**
  String get txYesSame;

  /// No description provided for @txYouReceived.
  ///
  /// In en, this message translates to:
  /// **'You received'**
  String get txYouReceived;

  /// No description provided for @txYouSpent.
  ///
  /// In en, this message translates to:
  /// **'You spent'**
  String get txYouSpent;

  /// No description provided for @txYouTransferred.
  ///
  /// In en, this message translates to:
  /// **'You transferred'**
  String get txYouTransferred;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the connection and try again.'**
  String get errNetwork;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the request (code {code}).'**
  String errServer(int code);

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errUnexpected;

  /// No description provided for @commonDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get commonDiscardTitle;

  /// No description provided for @commonDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed here has not been saved.'**
  String get commonDiscardBody;

  /// No description provided for @commonDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscard;

  /// No description provided for @commonKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get commonKeepEditing;

  /// No description provided for @homeBalanceOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {Balance on 1 account} other {Balance across {count} accounts}}'**
  String homeBalanceOn(int count);

  /// No description provided for @homeBudgetOf.
  ///
  /// In en, this message translates to:
  /// **'{month} budget'**
  String homeBudgetOf(String month);

  /// No description provided for @homeBudgetFree.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String homeBudgetFree(String amount);

  /// No description provided for @homeBudgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String homeBudgetOver(String amount);

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get homeToday;

  /// No description provided for @homeBudgetAhead.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}, {ahead} ahead of pace.'**
  String homeBudgetAhead(String spent, String limit, String ahead);

  /// No description provided for @homeBudgetUnder.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}, under pace.'**
  String homeBudgetUnder(String spent, String limit);

  /// No description provided for @homeKeyNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String homeKeyNew(int count);

  /// No description provided for @homeNothing.
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get homeNothing;

  /// No description provided for @homeInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0 {today} =1 {tomorrow} other {in {days} days}}'**
  String homeInDays(int days);

  /// No description provided for @homeOverdue.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get homeOverdue;

  /// No description provided for @homeRunning.
  ///
  /// In en, this message translates to:
  /// **'{count} running'**
  String homeRunning(int count);

  /// No description provided for @homeComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeComingUp;

  /// No description provided for @homeRateOf.
  ///
  /// In en, this message translates to:
  /// **'Installment {n} of {total}'**
  String homeRateOf(int n, int total);

  /// No description provided for @homeRateTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String homeRateTitle(String name);

  /// No description provided for @homeKeyRates.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get homeKeyRates;

  /// No description provided for @movNetOf.
  ///
  /// In en, this message translates to:
  /// **'Net for {month}. Income {income}, expenses {expense}.'**
  String movNetOf(String month, String income, String expense);

  /// No description provided for @movNetPeriod.
  ///
  /// In en, this message translates to:
  /// **'Net for the period. Income {income}, expenses {expense}.'**
  String movNetPeriod(String income, String expense);

  /// No description provided for @movNoneIn.
  ///
  /// In en, this message translates to:
  /// **'No transactions in {month}.'**
  String movNoneIn(String month);

  /// No description provided for @movFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {No transactions found.} =1 {1 transaction found.} other {{count} transactions found.}}'**
  String movFound(int count);

  /// No description provided for @movFoundAverage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 transaction found} other {{count} transactions found}}, {average} per expense on average.'**
  String movFoundAverage(int count, String average);

  /// No description provided for @movEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period'**
  String get movEmptyTitle;

  /// No description provided for @movEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction, or widen the period from the filters.'**
  String get movEmptyBody;

  /// No description provided for @movEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get movEmptyAction;

  /// No description provided for @movToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get movToday;

  /// No description provided for @movYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get movYesterday;

  /// No description provided for @movOwnShare.
  ///
  /// In en, this message translates to:
  /// **'your share {amount}'**
  String movOwnShare(String amount);

  /// No description provided for @movPresetThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get movPresetThisMonth;

  /// No description provided for @movPresetLast7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get movPresetLast7;

  /// No description provided for @movPresetLast30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get movPresetLast30;

  /// No description provided for @movPresetThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get movPresetThisYear;

  /// No description provided for @movPresetPick.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get movPresetPick;

  /// No description provided for @movShowCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to show} =1{Show 1 transaction} other{Show {count} transactions}}'**
  String movShowCount(int count);

  /// No description provided for @movSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String movSelected(int count);

  /// No description provided for @movDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 transaction?} other{Delete {count} transactions?}}'**
  String movDeleteTitle(int count);

  /// No description provided for @movDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{names}, {total} in all. This cannot be undone.'**
  String movDeleteBody(String names, String total);

  /// No description provided for @movNamesJoin.
  ///
  /// In en, this message translates to:
  /// **'{list} and {last}'**
  String movNamesJoin(String list, String last);

  /// No description provided for @movNamesMore.
  ///
  /// In en, this message translates to:
  /// **'{list} and {count} more'**
  String movNamesMore(String list, int count);

  /// No description provided for @addDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get addDescription;

  /// No description provided for @addSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get addSplit;

  /// No description provided for @addSplitNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get addSplitNo;

  /// No description provided for @addBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete the last digit'**
  String get addBackspace;

  /// No description provided for @addTypicalSpend.
  ///
  /// In en, this message translates to:
  /// **'At {name} you spend {amount} on average.'**
  String addTypicalSpend(String name, String amount);

  /// No description provided for @addHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get addHowMany;

  /// No description provided for @addPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{person} other{people}}'**
  String addPeople(int count);

  /// No description provided for @addOffered.
  ///
  /// In en, this message translates to:
  /// **'Of which I offer'**
  String get addOffered;

  /// No description provided for @addOfferedLess.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get addOfferedLess;

  /// No description provided for @addOfferedMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get addOfferedMore;

  /// No description provided for @addAllAdvanced.
  ///
  /// In en, this message translates to:
  /// **'I advanced it all'**
  String get addAllAdvanced;

  /// No description provided for @addDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get addDone;

  /// No description provided for @addSplitIn.
  ///
  /// In en, this message translates to:
  /// **'In {count}'**
  String addSplitIn(int count);

  /// No description provided for @addSplitAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get addSplitAll;

  /// No description provided for @addSplitSentence.
  ///
  /// In en, this message translates to:
  /// **'The others owe you {others}. Only your share, {own}, counts.'**
  String addSplitSentence(String others, String own);

  /// No description provided for @addDateMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {when}. Turning faster jumps a week.'**
  String addDateMoved(String when);

  /// No description provided for @addReimburses.
  ///
  /// In en, this message translates to:
  /// **'Pays back'**
  String get addReimburses;

  /// No description provided for @addReimbursesNote.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t count as income: it closes what was owed for {title}.'**
  String addReimbursesNote(String title);

  /// No description provided for @addReimbursesMissing.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t count as income: the expense it closes is no longer there.'**
  String get addReimbursesMissing;

  /// No description provided for @detShared.
  ///
  /// In en, this message translates to:
  /// **'Shared expense'**
  String get detShared;

  /// No description provided for @detNotIncome.
  ///
  /// In en, this message translates to:
  /// **'A reimbursement does not count as income.'**
  String get detNotIncome;

  /// No description provided for @detYours.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get detYours;

  /// No description provided for @detReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get detReceived;

  /// No description provided for @detMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get detMissing;

  /// No description provided for @detBecomes.
  ///
  /// In en, this message translates to:
  /// **'Becomes'**
  String get detBecomes;

  /// No description provided for @detBalance.
  ///
  /// In en, this message translates to:
  /// **'balance {amount}'**
  String detBalance(String amount);

  /// No description provided for @detOthers.
  ///
  /// In en, this message translates to:
  /// **'Others {amount}'**
  String detOthers(String amount);

  /// No description provided for @detNotInstallment.
  ///
  /// In en, this message translates to:
  /// **'Not an installment'**
  String get detNotInstallment;

  /// No description provided for @detPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} plan'**
  String detPlanTitle(String name);

  /// No description provided for @detPlanFigures.
  ///
  /// In en, this message translates to:
  /// **'{count} × {amount}'**
  String detPlanFigures(int count, String amount);

  /// No description provided for @detPlanProgress.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {count} paid, {linked} linked to a transaction.'**
  String detPlanProgress(int paid, int count, int linked);

  /// No description provided for @detOpenPlan.
  ///
  /// In en, this message translates to:
  /// **'Open the plan'**
  String get detOpenPlan;

  /// No description provided for @detReimbursements.
  ///
  /// In en, this message translates to:
  /// **'Reimbursements'**
  String get detReimbursements;

  /// No description provided for @detLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link a reimbursement'**
  String get detLinkTitle;

  /// No description provided for @detLinkBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} still to come back. These are the incomes not yet linked.'**
  String detLinkBody(String amount);

  /// No description provided for @detLinkNone.
  ///
  /// In en, this message translates to:
  /// **'No free income to link.'**
  String get detLinkNone;

  /// No description provided for @detLinked.
  ///
  /// In en, this message translates to:
  /// **'Reimbursement linked'**
  String get detLinked;

  /// No description provided for @detUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Reimbursement unlinked'**
  String get detUnlinked;

  /// No description provided for @detUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get detUndo;

  /// No description provided for @detRepaidOf.
  ///
  /// In en, this message translates to:
  /// **'{date}, received {received} of {owed}'**
  String detRepaidOf(String date, String received, String owed);

  /// No description provided for @detTransferNote.
  ///
  /// In en, this message translates to:
  /// **'A transfer between your accounts: it counts as neither an expense nor an income.'**
  String get detTransferNote;

  /// No description provided for @detSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap the accounts'**
  String get detSwap;

  /// No description provided for @detEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get detEdit;

  /// No description provided for @detAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get detAmount;

  /// No description provided for @detNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No installment plans yet. Add one from Home, Installments.'**
  String get detNoPlans;

  /// No description provided for @detPosition.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String detPosition(int n, int m);

  /// No description provided for @detSplitOffer.
  ///
  /// In en, this message translates to:
  /// **'In {count}, I offer {offered}'**
  String detSplitOffer(int count, int offered);

  /// No description provided for @detYourShare.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get detYourShare;

  /// No description provided for @detLinkBodyDone.
  ///
  /// In en, this message translates to:
  /// **'These are the incomes not yet linked.'**
  String get detLinkBodyDone;

  /// No description provided for @revOneByOne.
  ///
  /// In en, this message translates to:
  /// **'One at a time'**
  String get revOneByOne;

  /// No description provided for @revList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get revList;

  /// No description provided for @revShowList.
  ///
  /// In en, this message translates to:
  /// **'Show the list'**
  String get revShowList;

  /// No description provided for @revShowCards.
  ///
  /// In en, this message translates to:
  /// **'Show one at a time'**
  String get revShowCards;

  /// No description provided for @revPosition.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String revPosition(int n, int total);

  /// No description provided for @revFromToday.
  ///
  /// In en, this message translates to:
  /// **'{source}, today at {time}'**
  String revFromToday(String source, String time);

  /// No description provided for @revFromDay.
  ///
  /// In en, this message translates to:
  /// **'{source}, {day}'**
  String revFromDay(String source, String day);

  /// No description provided for @revRowToday.
  ///
  /// In en, this message translates to:
  /// **'{source}, today'**
  String revRowToday(String source);

  /// No description provided for @revRowYesterday.
  ///
  /// In en, this message translates to:
  /// **'{source}, yesterday'**
  String revRowYesterday(String source);

  /// No description provided for @revCategorySuggested.
  ///
  /// In en, this message translates to:
  /// **'Category, suggested'**
  String get revCategorySuggested;

  /// No description provided for @revNoCategory.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get revNoCategory;

  /// No description provided for @revPickAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick the account to book it on.'**
  String get revPickAccount;

  /// No description provided for @revDuplicateCaption.
  ///
  /// In en, this message translates to:
  /// **'It may already be in the account. The dot marks what differs.'**
  String get revDuplicateCaption;

  /// No description provided for @revFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get revFieldName;

  /// No description provided for @revFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get revFieldAmount;

  /// No description provided for @revSameNote.
  ///
  /// In en, this message translates to:
  /// **'“Yes” drops the draft and keeps the transaction you already have.'**
  String get revSameNote;

  /// No description provided for @revUnreadFigure.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t read it'**
  String get revUnreadFigure;

  /// No description provided for @revUnreadNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification with no readable amount'**
  String get revUnreadNotification;

  /// No description provided for @revUnreadEmail.
  ///
  /// In en, this message translates to:
  /// **'Email with no readable amount'**
  String get revUnreadEmail;

  /// No description provided for @revUnreadCaption.
  ///
  /// In en, this message translates to:
  /// **'It stays here until you decide: nothing is lost.'**
  String get revUnreadCaption;

  /// No description provided for @revRawText.
  ///
  /// In en, this message translates to:
  /// **'Text received'**
  String get revRawText;

  /// No description provided for @revCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get revCopy;

  /// No description provided for @revCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get revCopied;

  /// No description provided for @revFillByHand.
  ///
  /// In en, this message translates to:
  /// **'Fill in by hand'**
  String get revFillByHand;

  /// No description provided for @revKindCaption.
  ///
  /// In en, this message translates to:
  /// **'The message doesn\'t say whether the money left or was only moved.'**
  String get revKindCaption;

  /// No description provided for @revAnExpense.
  ///
  /// In en, this message translates to:
  /// **'An expense'**
  String get revAnExpense;

  /// No description provided for @revMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get revMoneyOut;

  /// No description provided for @revATransfer.
  ///
  /// In en, this message translates to:
  /// **'A transfer'**
  String get revATransfer;

  /// No description provided for @revBetweenYours.
  ///
  /// In en, this message translates to:
  /// **'Between your accounts'**
  String get revBetweenYours;

  /// No description provided for @revToWhich.
  ///
  /// In en, this message translates to:
  /// **'To which account'**
  String get revToWhich;

  /// No description provided for @revApproveTransfer.
  ///
  /// In en, this message translates to:
  /// **'Approve transfer'**
  String get revApproveTransfer;

  /// No description provided for @revForeignCaption.
  ///
  /// In en, this message translates to:
  /// **'That is {original} at today’s ECB rate. Correct it if the charge differs.'**
  String revForeignCaption(String original);

  /// No description provided for @revForeignNoRate.
  ///
  /// In en, this message translates to:
  /// **'Type the amount in euros. The original is {original}.'**
  String revForeignNoRate(String original);

  /// No description provided for @revForeignNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount in euros is needed.'**
  String get revForeignNeedAmount;

  /// No description provided for @revRowKind.
  ///
  /// In en, this message translates to:
  /// **'Expense or transfer?'**
  String get revRowKind;

  /// No description provided for @revRowForeign.
  ///
  /// In en, this message translates to:
  /// **'Amount in euros to confirm'**
  String get revRowForeign;

  /// No description provided for @revRowUnreadable.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t read it'**
  String get revRowUnreadable;

  /// No description provided for @revRowNotification.
  ///
  /// In en, this message translates to:
  /// **'{source} notification'**
  String revRowNotification(String source);

  /// No description provided for @revRowEmail.
  ///
  /// In en, this message translates to:
  /// **'{source} email'**
  String revRowEmail(String source);

  /// No description provided for @revApproveReady.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Approve the ready one} other{Approve the {count} ready ones}}'**
  String revApproveReady(int count);

  /// No description provided for @revApproveRow.
  ///
  /// In en, this message translates to:
  /// **'Approve, {name}'**
  String revApproveRow(String name);

  /// No description provided for @revBooked.
  ///
  /// In en, this message translates to:
  /// **'{name} booked'**
  String revBooked(String name);

  /// No description provided for @revBookedMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 booked} other{{count} booked}}'**
  String revBookedMany(int count);

  /// No description provided for @revIgnored.
  ///
  /// In en, this message translates to:
  /// **'{name} ignored'**
  String revIgnored(String name);

  /// No description provided for @revNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get revNothing;

  /// No description provided for @revTally.
  ///
  /// In en, this message translates to:
  /// **'Today you booked {booked, plural, =1{1 transaction} other{{booked} transactions}} and ignored {ignored}.'**
  String revTally(int booked, int ignored);

  /// No description provided for @revTallyNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left waiting.'**
  String get revTallyNone;

  /// No description provided for @revSources.
  ///
  /// In en, this message translates to:
  /// **'Where I read from'**
  String get revSources;

  /// No description provided for @revSourceEmail.
  ///
  /// In en, this message translates to:
  /// **'Widiba emails'**
  String get revSourceEmail;

  /// No description provided for @revSourceRevolut.
  ///
  /// In en, this message translates to:
  /// **'Revolut notifications'**
  String get revSourceRevolut;

  /// No description provided for @revSourcePayPal.
  ///
  /// In en, this message translates to:
  /// **'PayPal notifications'**
  String get revSourcePayPal;

  /// No description provided for @revOnSingular.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get revOnSingular;

  /// No description provided for @revOnPlural.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get revOnPlural;

  /// No description provided for @revOffSingular.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get revOffSingular;

  /// No description provided for @revOffPlural.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get revOffPlural;

  /// No description provided for @revAllSeen.
  ///
  /// In en, this message translates to:
  /// **'All seen'**
  String get revAllSeen;

  /// No description provided for @revBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get revBackHome;

  /// No description provided for @rcvOwe.
  ///
  /// In en, this message translates to:
  /// **'You are owed'**
  String get rcvOwe;

  /// No description provided for @rcvOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 shared expense.} other{On {count} shared expenses.}}'**
  String rcvOn(int count);

  /// No description provided for @rcvLine.
  ///
  /// In en, this message translates to:
  /// **'{date}. {owed} owed, {received} received.'**
  String rcvLine(String date, String owed, String received);

  /// No description provided for @rcvLineNone.
  ///
  /// In en, this message translates to:
  /// **'{date}. {owed} owed, nothing received.'**
  String rcvLineNone(String date, String owed);

  /// No description provided for @rcvEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive'**
  String get rcvEmptyTitle;

  /// No description provided for @rcvEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you split an expense, what you are owed appears here.'**
  String get rcvEmptyBody;

  /// No description provided for @statsScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statsScopeAll;

  /// No description provided for @statsReadingMonth.
  ///
  /// In en, this message translates to:
  /// **'{flow, select, expenses{Spent in {month}} income{Earned in {month}} other{Net for {month}}}'**
  String statsReadingMonth(String flow, String month);

  /// No description provided for @statsReadingDay.
  ///
  /// In en, this message translates to:
  /// **'{flow, select, expenses{Spent by {date}} income{Earned by {date}} other{Net by {date}}}'**
  String statsReadingDay(String flow, String date, String elide);

  /// No description provided for @statsReadingYear.
  ///
  /// In en, this message translates to:
  /// **'{flow, select, expenses{Spent in {year}} income{Earned in {year}} other{Net for {year}}}'**
  String statsReadingYear(String flow, String year);

  /// No description provided for @statsBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{{free} of budget left, today is the last day.} =1{{free} of budget left for 1 day.} other{{free} of budget left for {days} days.}}'**
  String statsBudgetLeft(String free, int days);

  /// No description provided for @statsBudgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the {limit} budget'**
  String statsBudgetOver(String amount, String limit);

  /// No description provided for @statsBudgetUnder.
  ///
  /// In en, this message translates to:
  /// **'{amount} under the {limit} budget'**
  String statsBudgetUnder(String amount, String limit);

  /// No description provided for @statsSameDate.
  ///
  /// In en, this message translates to:
  /// **'In {month}, on the same date, you were at {amount}.'**
  String statsSameDate(String month, String amount);

  /// No description provided for @statsCumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get statsCumulative;

  /// No description provided for @statsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get statsPerDay;

  /// No description provided for @statsChartBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String statsChartBudget(String amount);

  /// No description provided for @statsChartForecast.
  ///
  /// In en, this message translates to:
  /// **'{amount} by month end'**
  String statsChartForecast(String amount);

  /// No description provided for @statsTodayMark.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get statsTodayMark;

  /// No description provided for @statsTileVs.
  ///
  /// In en, this message translates to:
  /// **'vs {month}'**
  String statsTileVs(String month);

  /// No description provided for @statsWhereTo.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get statsWhereTo;

  /// No description provided for @statsLegendBudget.
  ///
  /// In en, this message translates to:
  /// **'budget'**
  String get statsLegendBudget;

  /// No description provided for @statsLegendOver.
  ///
  /// In en, this message translates to:
  /// **'over budget'**
  String get statsLegendOver;

  /// No description provided for @statsTagsNote.
  ///
  /// In en, this message translates to:
  /// **'Percentages are of the total spent. An expense can have several tags, or none: {amount} of it has none.'**
  String statsTagsNote(String amount);

  /// No description provided for @statsLegendIn.
  ///
  /// In en, this message translates to:
  /// **'Income, above'**
  String get statsLegendIn;

  /// No description provided for @statsLegendOut.
  ///
  /// In en, this message translates to:
  /// **'Expenses, below'**
  String get statsLegendOut;

  /// No description provided for @statsLegendLoss.
  ///
  /// In en, this message translates to:
  /// **'Month at a loss'**
  String get statsLegendLoss;

  /// No description provided for @statsInOut.
  ///
  /// In en, this message translates to:
  /// **'Income {income}, expenses {expense}.'**
  String statsInOut(String income, String expense);

  /// No description provided for @statsSavedPct.
  ///
  /// In en, this message translates to:
  /// **'Put aside {pct}%.'**
  String statsSavedPct(int pct);

  /// No description provided for @statsMonthByMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get statsMonthByMonth;

  /// No description provided for @statsColExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statsColExpenses;

  /// No description provided for @statsColNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get statsColNet;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {month}'**
  String statsEmptyTitle(String month);

  /// No description provided for @statsEmptyTitleYear.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {year}'**
  String statsEmptyTitleYear(String year);

  /// No description provided for @statsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions this month. Scroll the scale above to change the period.'**
  String get statsEmptyBody;

  /// No description provided for @statsEmptyBodyYear.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions this year. Scroll the scale above to change the period.'**
  String get statsEmptyBodyYear;

  /// No description provided for @statsCatMonth.
  ///
  /// In en, this message translates to:
  /// **'In {month}, {pct}% of the total'**
  String statsCatMonth(String month, int pct);

  /// No description provided for @statsCatYear.
  ///
  /// In en, this message translates to:
  /// **'In {year}, {pct}% of the total'**
  String statsCatYear(String year, int pct);

  /// No description provided for @statsTileAvgMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly average'**
  String get statsTileAvgMonth;

  /// No description provided for @statsTileHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get statsTileHighest;

  /// No description provided for @statsLastTwelve.
  ///
  /// In en, this message translates to:
  /// **'Last twelve months'**
  String get statsLastTwelve;

  /// No description provided for @statsAvgChart.
  ///
  /// In en, this message translates to:
  /// **'average {amount}'**
  String statsAvgChart(String amount);

  /// No description provided for @statsYourShare.
  ///
  /// In en, this message translates to:
  /// **'your share'**
  String get statsYourShare;

  /// No description provided for @pivaDlOriginOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official deadline'**
  String get pivaDlOriginOfficial;

  /// No description provided for @pivaDlOriginEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get pivaDlOriginEstimate;

  /// No description provided for @pivaDlPaidNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get pivaDlPaidNo;

  /// No description provided for @pivaDlUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get pivaDlUnpaid;

  /// No description provided for @pivaDlChangeDay.
  ///
  /// In en, this message translates to:
  /// **'Change the day'**
  String get pivaDlChangeDay;

  /// No description provided for @pivaProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get pivaProfileTitle;

  /// No description provided for @pivaProfileMinisterial.
  ///
  /// In en, this message translates to:
  /// **'ministerial'**
  String get pivaProfileMinisterial;

  /// No description provided for @pivaProfileStartupUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {year}'**
  String pivaProfileStartupUntil(String year);

  /// No description provided for @pivaProfileStartupReduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced for the first five years'**
  String get pivaProfileStartupReduced;

  /// No description provided for @pivaProfileCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories that count'**
  String get pivaProfileCategories;

  /// No description provided for @pivaProfileNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'None chosen'**
  String get pivaProfileNoneChosen;

  /// No description provided for @pivaDeclEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get pivaDeclEntryTitle;

  /// No description provided for @pivaDeclEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Collected in {year}'**
  String pivaDeclEntryLabel(String year);

  /// No description provided for @pivaDeclEntryGross.
  ///
  /// In en, this message translates to:
  /// **'Gross, as banked{integrativo, select, yes{, contributo integrativo included} other{}}.'**
  String pivaDeclEntryGross(String integrativo);

  /// No description provided for @pivaDeclEntryStart.
  ///
  /// In en, this message translates to:
  /// **'The ledger starts on {date} and for {year} it says {amount}.'**
  String pivaDeclEntryStart(String date, String year, String amount);

  /// No description provided for @pivaDeclEntryStartOnly.
  ///
  /// In en, this message translates to:
  /// **'The ledger starts on {date}.'**
  String pivaDeclEntryStartOnly(String date);

  /// No description provided for @pivaDeclEntryEmpty.
  ///
  /// In en, this message translates to:
  /// **'The ledger has no transactions yet.'**
  String get pivaDeclEntryEmpty;

  /// No description provided for @pivaDeclFromLedger.
  ///
  /// In en, this message translates to:
  /// **'From the ledger'**
  String get pivaDeclFromLedger;

  /// No description provided for @setErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get setErrName;

  /// No description provided for @setWalletDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get setWalletDefault;

  /// No description provided for @setWalletDefaultSince.
  ///
  /// In en, this message translates to:
  /// **'Default, from {date}'**
  String setWalletDefaultSince(String date);

  /// No description provided for @setWalletDefaultAll.
  ///
  /// In en, this message translates to:
  /// **'Default, all transactions'**
  String get setWalletDefaultAll;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @setFieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get setFieldIcon;

  /// No description provided for @intTabCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get intTabCloud;

  /// No description provided for @intTabBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get intTabBank;

  /// No description provided for @intTabBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get intTabBackup;

  /// No description provided for @intLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get intLastSync;

  /// No description provided for @intSyncInStep.
  ///
  /// In en, this message translates to:
  /// **'{day}. Phone and server are in step.'**
  String intSyncInStep(String day);

  /// No description provided for @intSyncDetail.
  ///
  /// In en, this message translates to:
  /// **'{day}. {detail}'**
  String intSyncDetail(String day, String detail);

  /// No description provided for @intSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'{day}. It did not go through.'**
  String intSyncFailed(String day);

  /// No description provided for @intSyncExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again.'**
  String get intSyncExpired;

  /// No description provided for @intServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Change server'**
  String get intServerTitle;

  /// No description provided for @intDriveBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up to Drive now'**
  String get intDriveBackupNow;

  /// No description provided for @intDriveRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from Drive'**
  String get intDriveRestore;

  /// No description provided for @intSheetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update the sheet now'**
  String get intSheetUpdate;

  /// No description provided for @intSheetLast.
  ///
  /// In en, this message translates to:
  /// **'Last time {when}'**
  String intSheetLast(String when);

  /// No description provided for @intWidiba.
  ///
  /// In en, this message translates to:
  /// **'Widiba emails'**
  String get intWidiba;

  /// No description provided for @intWidibaSub.
  ///
  /// In en, this message translates to:
  /// **'Drafts from widiba@widiba.it'**
  String get intWidibaSub;

  /// No description provided for @intReadEmails.
  ///
  /// In en, this message translates to:
  /// **'Read emails now'**
  String get intReadEmails;

  /// No description provided for @intRevolut.
  ///
  /// In en, this message translates to:
  /// **'Revolut notifications'**
  String get intRevolut;

  /// No description provided for @intRevolutSub.
  ///
  /// In en, this message translates to:
  /// **'Drafts from push notifications'**
  String get intRevolutSub;

  /// No description provided for @intPayPal.
  ///
  /// In en, this message translates to:
  /// **'PayPal notifications'**
  String get intPayPal;

  /// No description provided for @intPayPalSub.
  ///
  /// In en, this message translates to:
  /// **'Money received and sent'**
  String get intPayPalSub;

  /// No description provided for @intReadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Read notifications now'**
  String get intReadNotifications;

  /// No description provided for @intStatement.
  ///
  /// In en, this message translates to:
  /// **'Import Revolut statement'**
  String get intStatement;

  /// No description provided for @intStatementSub.
  ///
  /// In en, this message translates to:
  /// **'From CSV, skips duplicates'**
  String get intStatementSub;

  /// No description provided for @intCaptureLabel.
  ///
  /// In en, this message translates to:
  /// **'Capture from notifications'**
  String get intCaptureLabel;

  /// No description provided for @intAccessMissing.
  ///
  /// In en, this message translates to:
  /// **'Access is missing'**
  String get intAccessMissing;

  /// No description provided for @intAccessMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Without it, Revolut and PayPal notifications do not become drafts.'**
  String get intAccessMissingBody;

  /// No description provided for @intAccessGranted.
  ///
  /// In en, this message translates to:
  /// **'Access granted'**
  String get intAccessGranted;

  /// No description provided for @intAccessGrantedBody.
  ///
  /// In en, this message translates to:
  /// **'Revolut and PayPal notifications become drafts.'**
  String get intAccessGrantedBody;

  /// No description provided for @intCaptureOff.
  ///
  /// In en, this message translates to:
  /// **'Capture is off'**
  String get intCaptureOff;

  /// No description provided for @intCaptureOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Revolut or PayPal to read their notifications.'**
  String get intCaptureOffBody;

  /// No description provided for @intBackupWhen.
  ///
  /// In en, this message translates to:
  /// **'{day}, succeeded.'**
  String intBackupWhen(String day);

  /// No description provided for @intAutoBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Every day, on Drive too if connected'**
  String get intAutoBackupSub;

  /// No description provided for @intBackupTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get intBackupTime;

  /// No description provided for @intBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get intBackupFolder;

  /// No description provided for @intFolderDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (internal)'**
  String get intFolderDefault;

  /// No description provided for @intFileGroup.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get intFileGroup;

  /// No description provided for @intExportSub.
  ///
  /// In en, this message translates to:
  /// **'A file on the phone'**
  String get intExportSub;

  /// No description provided for @intImportSub.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get intImportSub;

  /// No description provided for @intImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import the backup?'**
  String get intImportTitle;

  /// No description provided for @intImportBody.
  ///
  /// In en, this message translates to:
  /// **'It replaces all current data. This cannot be undone.'**
  String get intImportBody;

  /// No description provided for @intImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get intImport;

  /// No description provided for @authBalanceOff.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get authBalanceOff;

  /// No description provided for @authShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get authShow;

  /// No description provided for @authHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get authHide;

  /// No description provided for @authSameCredentials.
  ///
  /// In en, this message translates to:
  /// **'The same credentials as the Ledger on the web'**
  String get authSameCredentials;

  /// No description provided for @authServerSilent.
  ///
  /// In en, this message translates to:
  /// **'not answering'**
  String get authServerSilent;

  /// No description provided for @authServerDownTitle.
  ///
  /// In en, this message translates to:
  /// **'The server isn\'t answering'**
  String get authServerDownTitle;

  /// No description provided for @authServerSheet.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get authServerSheet;

  /// No description provided for @authServerHint.
  ///
  /// In en, this message translates to:
  /// **'The phone has to be on the same Wi-Fi network as the server. The address is your home PocketBase\'s.'**
  String get authServerHint;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authBack;

  /// No description provided for @authTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get authTryAgain;

  /// No description provided for @authFirstAlignment.
  ///
  /// In en, this message translates to:
  /// **'First alignment'**
  String get authFirstAlignment;

  /// No description provided for @authOnServer.
  ///
  /// In en, this message translates to:
  /// **'On the server'**
  String get authOnServer;

  /// No description provided for @authOnPhone.
  ///
  /// In en, this message translates to:
  /// **'On the phone'**
  String get authOnPhone;

  /// No description provided for @authTransactionsUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {transaction} other {transactions}}'**
  String authTransactionsUnit(int count);

  /// No description provided for @authCaptionPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'The phone is empty: it is best to download everything from the server. You can redo it in Settings, Integrations.'**
  String get authCaptionPhoneEmpty;

  /// No description provided for @authCaptionServerEmpty.
  ///
  /// In en, this message translates to:
  /// **'The server is empty: it is best to upload the phone\'s data. You can redo it in Settings, Integrations.'**
  String get authCaptionServerEmpty;

  /// No description provided for @authCaptionBoth.
  ///
  /// In en, this message translates to:
  /// **'The phone and the server both hold data: choose which of the two is right. You can redo it in Settings, Integrations.'**
  String get authCaptionBoth;

  /// No description provided for @authCaptionNone.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to line up: you can start from scratch.'**
  String get authCaptionNone;

  /// No description provided for @authNothingToDownload.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to download'**
  String get authNothingToDownload;

  /// No description provided for @authNothingToUpload.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to upload'**
  String get authNothingToUpload;

  /// No description provided for @authDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading from the server'**
  String get authDownloading;

  /// No description provided for @authUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading to the server'**
  String get authUploading;

  /// No description provided for @authRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring the backup'**
  String get authRestoring;

  /// No description provided for @authOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String authOfTotal(String total);

  /// No description provided for @authDownloadFirst.
  ///
  /// In en, this message translates to:
  /// **'Accounts and categories first, then the transactions.'**
  String get authDownloadFirst;

  /// No description provided for @authDownloadMore.
  ///
  /// In en, this message translates to:
  /// **'Accounts and categories are already here. Some transactions are still to come.'**
  String get authDownloadMore;

  /// No description provided for @authUploadCaption.
  ///
  /// In en, this message translates to:
  /// **'Sending accounts, categories and transactions. It takes a moment.'**
  String get authUploadCaption;

  /// No description provided for @authRestoreCaption.
  ///
  /// In en, this message translates to:
  /// **'Reading the file and uploading it to the server.'**
  String get authRestoreCaption;

  /// No description provided for @authNameWhileWaiting.
  ///
  /// In en, this message translates to:
  /// **'Meanwhile, what should I call you?'**
  String get authNameWhileWaiting;

  /// No description provided for @authNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should I call you?'**
  String get authNameTitle;

  /// No description provided for @authNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authNameHint;

  /// No description provided for @authNameNote.
  ///
  /// In en, this message translates to:
  /// **'It is only used to greet you on the home. You can change it any time in the profile.'**
  String get authNameNote;

  /// No description provided for @authStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get authStart;

  /// No description provided for @authAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done.'**
  String get authAllDone;

  /// No description provided for @authDownloadSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads the data to this phone'**
  String get authDownloadSetupSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
