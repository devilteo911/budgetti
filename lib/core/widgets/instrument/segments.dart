import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The slider: a groove with two or three words, the chosen one on the inverse
/// face (the dark key in light, the light one in dark). Equal parts, one line
/// each: the words never break, so they are short.
class InstrumentSegments<T extends Object> extends StatelessWidget {
  const InstrumentSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.onSheet = false,
  });

  /// A segment's visible face and its touch area, so tests can read them.
  static Key faceKey(Object value) => ValueKey('segment-face-$value');
  static Key hitKey(Object value) => ValueKey('segment-hit-$value');

  static const double _groove = 36;
  static const double _pill = 30;
  static const double _touch = 48;

  final List<({T value, String label})> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// The groove is on the white sheet, not on the grey body: the step the
  /// sheet's fields take (on the dark sheet `tile` would vanish into it).
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return SizedBox(
      height: _touch,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: _groove,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: onSheet ? t.sheetTile : t.tile,
                borderRadius: BorderRadius.circular(_groove / 2),
              ),
            ),
          ),
          Row(
            children: [
              for (final o in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: o.value == value,
                    label: o.label,
                    onTap: () => onChanged(o.value),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: hitKey(o.value),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(o.value),
                      child: SizedBox(
                        height: _touch,
                        child: Center(
                          child: AnimatedContainer(
                            key: faceKey(o.value),
                            duration: const Duration(milliseconds: 160),
                            height: _pill,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            alignment: Alignment.center,
                            decoration: o.value == value
                                ? BoxDecoration(
                                    color: t.inverseFace,
                                    borderRadius: BorderRadius.circular(
                                      _pill / 2,
                                    ),
                                  )
                                : null,
                            child: Text(
                              o.label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: StrumentoText.detail.copyWith(
                                fontWeight: o.value == value
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: o.value == value
                                    ? t.inverseText
                                    : t.soft,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
