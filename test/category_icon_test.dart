import 'package:budgetti/core/constants/category_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('categoryIcon', () {
    test('trusts a codepoint the picker could have produced', () {
      expect(
        categoryIcon('Whatever', iconCode: Icons.local_pizza.codePoint),
        IconData(Icons.local_pizza.codePoint, fontFamily: 'MaterialIcons'),
      );
    });

    test('ignores a stale codepoint and reads the name instead', () {
      // 59600 is the legacy code that made "Shopping" render as a boat.
      expect(categoryIcon('Shopping', iconCode: 59600), Icons.shopping_bag);
    });

    test('matches Italian names too', () {
      expect(categoryIcon('Ristorante'), Icons.restaurant);
      expect(categoryIcon('Bollette'), Icons.receipt_long);
      expect(categoryIcon('Carburante'), Icons.local_gas_station);
    });

    test('falls back to a neutral glyph rather than a wrong one', () {
      expect(categoryIcon('Zxqv'), Icons.category_outlined);
      expect(categoryIcon('Zxqv', isIncome: true), Icons.payments);
    });
  });
}
