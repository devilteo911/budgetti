import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  final eur = NumberFormat.simpleCurrency(name: 'EUR', locale: 'it_IT');

  group('bareMoney: whole euros, no currency', () {
    test('a positive sum', () => expect(bareMoney(eur, 2584), '2.584'));

    test('a negative sum opens with a minus sign, not a hyphen', () {
      expect(bareMoney(eur, -3720), '−3.720');
    });

    test('a negative that rounds to nothing is a plain zero', () {
      expect(bareMoney(eur, -0.2), '0');
    });
  });
}
