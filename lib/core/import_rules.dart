import 'package:intl/intl.dart';

/// What the import preview's display says: how many rows are in the file (or
/// still in it, once some were taken off) and what they add up to.
({int count, double total}) previewReading(Iterable<double> amounts) {
  final all = amounts.toList();
  // Cents, so a float sum that drifts reads as it should.
  final total = (all.fold(0.0, (a, b) => a + b) * 100).round() / 100;
  return (count: all.length, total: total);
}

/// "ESSELUNGA MILANO" -> "Esselunga Milano": banks write their names in
/// capitals, a list reads better in words.
// ponytail: the notification parsers and the Sheets mapper keep a private copy
// each of this: they mirror web/src, and one shared helper would drift from it.
String importTitle(String s) => s
    .split(' ')
    .map(
      (w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase(),
    )
    .join(' ');

/// "3 dicembre", or "28 novembre 2025" for another year: the line under a row.
String importDay(DateTime day, DateTime now, String locale) => DateFormat(
  day.year == now.year ? 'd MMMM' : 'd MMMM y',
  locale,
).format(day);
