import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/installment.dart';
import 'package:intl/intl.dart';

/// "24 × 95,80 €", "2 rate, la prossima 140,00 €", with the down payment in
/// front when there was one.
String planFigures(
  AppLocalizations l10n,
  NumberFormat currency,
  Installment plan, [
  DateTime? now,
]) {
  final amount = currency.format(plan.nextAmount(now));
  final rates = plan.isCustom
      ? l10n.detPlanByHand(plan.installmentCount, amount)
      : l10n.detPlanFigures(plan.installmentCount, amount);
  return plan.downPayment > 0
      ? l10n.detPlanDown(currency.format(plan.downPayment), rates)
      : rates;
}

/// [progress] ("7/24 pagate, …" counts rates), saying so when a down payment
/// was paid too.
String withDown(AppLocalizations l10n, Installment plan, String progress) =>
    plan.downPayment > 0 ? l10n.instDownAnd(progress) : progress;
