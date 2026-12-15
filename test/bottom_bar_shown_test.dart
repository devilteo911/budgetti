import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bottom bar and Movimenti's selection bar never stand together, and a
/// selection never takes the bar away from another tab.
void main() {
  bool shown({bool keyboard = false, int branch = 0, bool selecting = false}) =>
      bottomBarShown(
        keyboardOpen: keyboard,
        branch: branch,
        selecting: selecting,
      );

  test('it is there by default', () {
    expect(shown(), isTrue);
    expect(shown(branch: kMovimentiBranch), isTrue);
  });

  test('selecting rows in Movimenti gives the place to the selection bar', () {
    expect(shown(branch: kMovimentiBranch, selecting: true), isFalse);
  });

  test('a selection left behind does not hide it on another tab', () {
    expect(shown(branch: 0, selecting: true), isTrue);
    expect(shown(branch: 3, selecting: true), isTrue);
  });

  test('the keyboard hides it anywhere', () {
    expect(shown(keyboard: true), isFalse);
    expect(shown(keyboard: true, branch: kMovimentiBranch), isFalse);
  });

  group('Movimenti holds Back', () {
    test('while rows are selected, or a search is on, and not otherwise', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(movimentiHoldsBackProvider), isFalse);

      c.read(transactionSelectionProvider.notifier).toggle('a');
      expect(c.read(movimentiHoldsBackProvider), isTrue);
      c.read(transactionSelectionProvider.notifier).clear();
      expect(c.read(movimentiHoldsBackProvider), isFalse);

      c.read(transactionSearchProvider.notifier).set('esse');
      expect(c.read(movimentiHoldsBackProvider), isTrue);
      c.read(transactionSearchProvider.notifier).close();
      expect(c.read(movimentiHoldsBackProvider), isFalse);
    });
  });
}
