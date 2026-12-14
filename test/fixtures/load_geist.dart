import 'package:flutter/services.dart' show FontLoader, rootBundle;

/// Loads the bundled Geist into the test engine. A test measures every font it
/// has not loaded with Ahem (each glyph as wide as the size), so a layout test
/// that checks what fits calls this first, as it waits on `GoogleFonts.pendingFonts`
/// for the old fonts.
Future<void> loadGeist() async {
  final loader = FontLoader('Geist');
  for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Geist-$weight.ttf'));
  }
  await loader.load();
}
