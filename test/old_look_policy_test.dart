import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Strumento's contract step (#83): nothing of the old look is left to be
/// reached for. Geist is the only face, the theme the only palette, and a
/// category or a tag is never a colour.
void main() {
  final sources = <File>[
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f,
  ];

  List<String> offenders(Pattern needle) => [
    for (final f in sources)
      if (f.readAsStringSync().contains(needle)) f.path,
  ];

  test('no GoogleFonts call, no ledger_style, no palette in lib/', () {
    expect(offenders('GoogleFonts'), isEmpty);
    expect(offenders('google_fonts'), isEmpty);
    expect(offenders('ledger_style'), isEmpty);
    expect(offenders('AppPalette'), isEmpty);
    expect(offenders('dynamic_color'), isEmpty);
    expect(offenders('buildCategoryColors'), isEmpty);
    expect(offenders('categoryColorCacheProvider'), isEmpty);
  });

  test('the old fonts and packages are out of the build', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('google_fonts')));
    expect(pubspec, isNot(contains('dynamic_color')));
    expect(Directory('assets/google_fonts').existsSync(), isFalse);
    // Geist stays, with its licence
    expect(File('assets/fonts/Geist-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/OFL.txt').existsSync(), isTrue);
  });
}
