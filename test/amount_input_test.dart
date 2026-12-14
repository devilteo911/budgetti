import 'package:budgetti/features/transactions/widgets/amount_hero_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

/// What the amount fields (the editor's amount, the others' share, the quick
/// edit) show and let through.
void main() {
  tearDown(() => Intl.defaultLocale = null);

  test('an amount is shown with the decimal separator of the language', () {
    Intl.defaultLocale = 'it';
    expect(amountText(30), '30,00');
    expect(amountText(1234.5), '1234,50');
    Intl.defaultLocale = 'en';
    expect(amountText(30), '30.00');
  });

  group('the amount formatter', () {
    String type(String old, String typed) => amountInputFormatter
        .formatEditUpdate(
          TextEditingValue(text: old),
          TextEditingValue(text: typed),
        )
        .text;

    test('takes digits and one separator, either one', () {
      expect(type('', '8'), '8');
      expect(type('80', '80,5'), '80,5');
      expect(type('80', '80.5'), '80.5');
      expect(type('', ''), '');
    });

    test('refuses letters and a second separator', () {
      // adb typed the description into the amount: "80QA cena 4".
      expect(type('80', '80Q'), '80');
      expect(type('80', '80QA cena 4'), '80');
      expect(type('80,5', '80,5,'), '80,5');
      expect(type('8', '-8'), '8');
    });
  });
}
