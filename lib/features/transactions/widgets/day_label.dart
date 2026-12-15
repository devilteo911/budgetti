import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/movimenti_rules.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// "Oggi", "Ieri", or "Venerdì 11": the heading of a day group.
String dayHeading(BuildContext context, DateTime day, DateTime now) {
  final l10n = context.l10n;
  return switch (dayKind(day, now)) {
    DayKind.today => l10n.movToday,
    DayKind.yesterday => l10n.movYesterday,
    DayKind.other => toBeginningOfSentenceCase(
      DateFormat(
        'EEEE d',
        Localizations.localeOf(context).toString(),
      ).format(day),
    )!,
  };
}

/// "Oggi", "Ieri", or "9 dicembre": a row's date where its group names no day.
String dayShort(BuildContext context, DateTime day, DateTime now) {
  final l10n = context.l10n;
  return switch (dayKind(day, now)) {
    DayKind.today => l10n.movToday,
    DayKind.yesterday => l10n.movYesterday,
    DayKind.other => DateFormat(
      'd MMMM',
      Localizations.localeOf(context).toString(),
    ).format(day),
  };
}

/// "3 nov → 9 nov": a stretch of days that is not a month, as a chip names it.
String rangeLabel(String locale, DateTime start, DateTime end) {
  final f = DateFormat('d MMM', locale);
  return '${f.format(start)} → ${f.format(end)}';
}

/// "Dicembre", or "Dicembre 2025" in another year: the heading of a month group.
String monthHeading(BuildContext context, DateTime month, DateTime now) {
  final locale = Localizations.localeOf(context).toString();
  return toBeginningOfSentenceCase(
    (month.year == now.year
            ? DateFormat.MMMM(locale)
            : DateFormat.yMMMM(locale))
        .format(month),
    locale,
  )!;
}
