import 'dart:math' as math;

import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Text keeps at least AA contrast (4.5:1) on every background the tokens put it
/// on, in both themes: the soft grey and the orange stay readable.
void main() {
  const aa = 4.5;

  test('the contrast of black on white is 21, of a colour on itself 1', () {
    expect(contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)), closeTo(21, 0.001));
    expect(contrast(const Color(0xFF5C5C61), const Color(0xFF5C5C61)), closeTo(1, 0.001));
  });

  for (final (name, t) in [('light', StrumentoTokens.light), ('dark', StrumentoTokens.dark)]) {
    final surfaces = {'body': t.body, 'tile': t.tile, 'screen': t.screen, 'sheet': t.sheet};

    for (final MapEntry(key: surface, value: color) in surfaces.entries) {
      test('[$name] ink on $surface', () => expect(contrast(t.ink, color), greaterThanOrEqualTo(aa)));
      test('[$name] soft text on $surface', () => expect(contrast(t.soft, color), greaterThanOrEqualTo(aa)));
      test('[$name] lamp as text on $surface', () => expect(contrast(t.lampText, color), greaterThanOrEqualTo(aa)));
    }

    // The label of the amber key, and the selected chip or segment.
    test('[$name] the label on amber', () => expect(contrast(t.onAmber, t.amber), greaterThanOrEqualTo(aa)));
    // The icon and the label on a dark key (the round keys, the irreversible bar button).
    test('[$name] the label on the key face', () => expect(contrast(t.onKey, t.keyFace), greaterThanOrEqualTo(aa)));
    test('[$name] text on the inverse face', () => expect(contrast(t.inverseText, t.inverseFace), greaterThanOrEqualTo(aa)));
  }

  test('the inverse pair is the dark face on light text in light, the reverse in dark', () {
    expect(StrumentoTokens.light.inverseFace.computeLuminance(), lessThan(StrumentoTokens.light.inverseText.computeLuminance()));
    expect(StrumentoTokens.dark.inverseFace.computeLuminance(), greaterThan(StrumentoTokens.dark.inverseText.computeLuminance()));
  });
}
