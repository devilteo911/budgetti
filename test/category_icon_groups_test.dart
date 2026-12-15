import 'dart:convert';
import 'dart:io';

import 'package:budgetti/core/constants/category_icons.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:flutter_test/flutter_test.dart';

/// The category editor's icon groups have their names in both languages (the
/// editor drawing them in the app language is `category_editor_screen_test.dart`).
void main() {
  // Every group, in picker order, as each language names it.
  for (final (tag, l10n, names) in [
    (
      'it',
      AppLocalizationsIt(),
      ['Più comuni', 'Cibo e bevande', 'Trasporti', 'Shopping', 'Intrattenimento', 'Salute e benessere', 'Casa e utenze', 'Lavoro e finanza', 'Viaggi'],
    ),
    (
      'en',
      AppLocalizationsEn(),
      ['Common', 'Food & Drink', 'Transport', 'Shopping', 'Entertainment', 'Health & Personal', 'Home & Utilities', 'Work & Finance', 'Travel'],
    ),
  ]) {
    test('[$tag] every icon group has its name', () {
      expect([for (final group in categoryIconGroups) group.label(l10n)], names);
    });

    // Read from the file itself: a key left out of one ARB is no compile error.
    test('[$tag] every icon group has a string in app_$tag.arb', () {
      final strings = jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync()) as Map;
      for (final group in categoryIconGroups) {
        final key = 'setIconGroup${group.id.name[0].toUpperCase()}${group.id.name.substring(1)}';
        expect(strings[key], isA<String>().having((s) => s.trim(), 'text', isNotEmpty), reason: key);
      }
    });
  }
}
