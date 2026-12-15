import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// KitStati: one toast, the kit's. A raw `SnackBar` in a screen is a grey
/// Material bar on a Strumento page, so none is built outside the kit.
void main() {
  test('no screen builds a SnackBar of its own', () {
    final raw = RegExp(r'(?<![A-Za-z])(SnackBar|SnackBarAction)\(');
    final offenders = <String>[
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            // the kit's own toast
            !f.path.endsWith('instrument/toast.dart') &&
            raw.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });
}
