import 'package:budgetti/core/import_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// What the import preview says about a file before anything is written
/// (`KitStati.png`, *Importa da Quicken*).
void main() {
  setUpAll(() async {
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  group('previewReading: the display of the preview', () {
    test('counts the rows and adds them to the cent', () {
      final r = previewReading([-61.30, -58.00, -74.90, -11.99, -23.40]);

      expect(r.count, 5);
      expect(r.total, -229.59);
    });

    test('a float sum that drifts is rounded to the cent', () {
      // 0.1 + 0.2 is 0.30000000000000004 in doubles
      expect(previewReading([0.1, 0.2]).total, 0.3);
      expect(previewReading([-1482.6, 0.1, 0.2]).total, -1482.3);
    });

    test('nothing to import reads zero, never minus zero', () {
      final r = previewReading(const []);

      expect(r.count, 0);
      expect(r.total, 0);
      expect(r.total.isNegative, isFalse);
      // a sum that rounds to nothing is a zero too
      expect(previewReading([-0.004]).total.isNegative, isFalse);
    });
  });

  group('importTitle: a bank writes its names in capitals', () {
    test('every word starts with a capital, the rest is lowered', () {
      expect(importTitle('ESSELUNGA MILANO'), 'Esselunga Milano');
      expect(importTitle('enel energia'), 'Enel Energia');
    });

    test('an empty name stays empty and spaces are kept', () {
      expect(importTitle(''), '');
      expect(importTitle('a  b'), 'A  B');
    });
  });

  group('importDay: the line under a row', () {
    final now = DateTime(2026, 12, 15);

    test('this year: the day and the month in full', () {
      expect(importDay(DateTime(2026, 12, 3), now, 'it'), '3 dicembre');
      expect(importDay(DateTime(2026, 11, 28), now, 'it'), '28 novembre');
      expect(importDay(DateTime(2026, 12, 3), now, 'en'), '3 December');
    });

    test('another year says which', () {
      expect(importDay(DateTime(2025, 11, 28), now, 'it'), '28 novembre 2025');
    });
  });
}
