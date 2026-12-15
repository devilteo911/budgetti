import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// The calculator keypad of the Aggiungi board: 7-8-9 and the back key, 4-5-6
/// and the scan key, 1-2-3 with Salva standing two keys tall, 0 and the decimal
/// separator. It only reports keys: a digit, `'.'` (whatever [decimal] shows) or
/// `'back'`; the screen owns the amount ([pressAmountKey]).
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.decimal,
    required this.onKey,
    required this.onScan,
    this.showScan = true,
    this.scanText,
    required this.onSave,
    required this.saveLabel,
    required this.scanLabel,
    required this.backLabel,
  });

  /// A key's face in tests: `Keypad.keyOf('7')`, `'back'`, `'scan'`, `'save'`.
  static Key keyOf(String key) => ValueKey('keypad-$key');

  static const double _gap = 8;
  static const double _height = 54;

  /// The separator the language writes ("," in Italian).
  final String decimal;
  final ValueChanged<String> onKey;
  final VoidCallback? onScan;

  /// False on a screen that cannot scan: its slot stays empty (a key that
  /// never works is worse than none), the grid does not move.
  final bool showScan;

  /// A word for the slot instead of the scanner's picture: on a screen that
  /// has another use for the key (the inbox's "Ignora"), it keeps the key and
  /// says what it does. It takes the back key's face, the amber is Salva's.
  final String? scanText;

  /// Null while a save is on its way: the key is off, not a second save.
  final VoidCallback? onSave;
  final String saveLabel;
  final String scanLabel;
  final String backLabel;

  Widget _digit(String d) => Expanded(
    child: _Key(
      id: d,
      label: d,
      tone: _KeyTone.plain,
      onPressed: () => onKey(d),
      child: _KeyText(d),
    ),
  );

  Widget _row(List<Widget> keys) => SizedBox(
    height: _height,
    child: Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: _gap),
          keys[i],
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final back = Expanded(
      child: _Key(
        id: 'back',
        label: backLabel,
        tone: _KeyTone.back,
        onPressed: () => onKey('back'),
        child: Icon(Icons.backspace_outlined, size: 24, color: t.ink),
      ),
    );
    final scan = Expanded(
      child: showScan
          ? _Key(
              id: 'scan',
              label: scanText ?? scanLabel,
              tone: scanText == null ? _KeyTone.scan : _KeyTone.back,
              onPressed: onScan,
              child: scanText == null
                  ? Icon(
                      Icons.document_scanner_outlined,
                      size: 24,
                      color: t.onAmber,
                    )
                  : Text(
                      scanText!,
                      style: StrumentoText.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: t.ink,
                      ),
                    ),
            )
          : const SizedBox.shrink(),
    );
    final save = _Key(
      id: 'save',
      label: saveLabel,
      tone: _KeyTone.save,
      onPressed: onSave,
      child: Text(
        saveLabel,
        style: StrumentoText.value.copyWith(
          fontWeight: FontWeight.w600,
          color: t.onAmber,
        ),
      ),
    );

    // Four equal columns and the gaps between them. Widths come from that one
    // number: flex ratios would hand the gaps' share to the wider keys.
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - 3 * _gap) / 4;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row([_digit('7'), _digit('8'), _digit('9'), back]),
            const SizedBox(height: _gap),
            _row([_digit('4'), _digit('5'), _digit('6'), scan]),
            const SizedBox(height: _gap),
            SizedBox(
              height: _height * 2 + _gap,
              child: Row(
                children: [
                  SizedBox(
                    width: 3 * w + 2 * _gap,
                    child: Column(
                      children: [
                        _row([_digit('1'), _digit('2'), _digit('3')]),
                        const SizedBox(height: _gap),
                        _row([
                          SizedBox(
                            width: 2 * w + _gap,
                            child: _Key(
                              id: '0',
                              label: '0',
                              tone: _KeyTone.plain,
                              onPressed: () => onKey('0'),
                              child: const _KeyText('0'),
                            ),
                          ),
                          Expanded(
                            child: _Key(
                              id: '.',
                              label: decimal,
                              tone: _KeyTone.plain,
                              onPressed: () => onKey('.'),
                              child: _KeyText(decimal),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(width: _gap),
                  Expanded(child: save),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _KeyTone { plain, back, scan, save }

class _KeyText extends StatelessWidget {
  const _KeyText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: StrumentoText.figureSheet.copyWith(
      fontSize: 26,
      color: StrumentoTokens.of(context).ink,
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({
    required this.id,
    required this.label,
    required this.tone,
    required this.onPressed,
    required this.child,
  });

  /// The edge of the amber keys: their own colour, a shade down.
  static const double _edge = 3;

  final String id;
  final String label;
  final _KeyTone tone;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final (face, edge) = switch (tone) {
      _KeyTone.plain => (t.tile, null),
      _KeyTone.back => (
        Color.alphaBlend(t.ink.withValues(alpha: 0.08), t.tile),
        null,
      ),
      _KeyTone.scan => (
        t.lamp,
        Color.lerp(t.lamp, const Color(0xFF000000), 0.12),
      ),
      _KeyTone.save => (t.amber, t.amberEdge),
    };
    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: Pressable(
          onPressed: onPressed,
          pressedScale: 0.96,
          builder: (context, pressed) => SizedBox.expand(
            key: Keypad.keyOf(id),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: edge ?? face,
                borderRadius: radius,
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: edge == null ? 0 : _edge),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: face, borderRadius: radius),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
