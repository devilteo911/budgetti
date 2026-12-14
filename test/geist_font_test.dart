import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

/// Geist ships inside the app: the four weights the boards use are assets, and
/// the font licence travels with them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final file in [
    'Geist-Light.ttf',
    'Geist-Regular.ttf',
    'Geist-Medium.ttf',
    'Geist-SemiBold.ttf',
    'OFL.txt',
  ]) {
    test('assets/fonts/$file is bundled', () async {
      final data = await rootBundle.load('assets/fonts/$file');
      expect(data.lengthInBytes, greaterThan(1000));
    });
  }
}
