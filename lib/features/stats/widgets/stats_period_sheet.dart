import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/features/transactions/widgets/movimenti_filter_sheet.dart'
    show FilterPill;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The filter key of Statistiche: jump to any of the last six years, and in a
/// month view to any month of it, in one touch (the ruler only steps). Each
/// chip applies at once. [now] pins "today" for a test; the clock when null.
class StatsPeriodSheet extends ConsumerWidget {
  const StatsPeriodSheet({super.key, this.now});

  final DateTime? now;

  /// A year's chip and a month's, so a test can touch them.
  static Key yearKey(int year) => ValueKey('period-year-$year');
  static Key monthKey(int month) => ValueKey('period-month-$month');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final today = now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final period = ref.watch(selectedStatsPeriodProvider);
    final notifier = ref.read(selectedStatsPeriodProvider.notifier);
    final inMonths = period.month != null;

    void pick(int year, int? month) {
      var m = month;
      // never a month that has not come, in the year that is running
      if (m != null && year == today.year && m > today.month) m = today.month;
      notifier.set(StatsPeriod(year: year, month: m));
    }

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 15, bottom: 7),
      child: Text(text, style: StrumentoText.label.copyWith(color: t.soft)),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Padding(
          padding: EdgeInsets.fromLTRB(22, 7, 22, sheetBottomPadding(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.txDateRange,
                style: StrumentoText.name.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              label(context.l10n.statsYear),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var y = today.year; y > today.year - 6; y--)
                    FilterPill(
                      key: yearKey(y),
                      label: '$y',
                      selected: y == period.year,
                      onTap: () {
                        pick(y, period.month);
                        if (!inMonths) Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
              if (inMonths) ...[
                label(context.l10n.statsMonth),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var m = 1; m <= 12; m++)
                      if (period.year != today.year || m <= today.month)
                        FilterPill(
                          key: monthKey(m),
                          label: toBeginningOfSentenceCase(
                            DateFormat.MMM(locale).format(DateTime(2000, m)),
                            locale,
                          ).replaceAll('.', ''),
                          selected: m == period.month,
                          onTap: () {
                            pick(period.year, m);
                            Navigator.of(context).pop();
                          },
                        ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
