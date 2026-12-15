import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:flutter/material.dart';

/// The card that says what is wrong, on the grey body: a label with the [lamp]
/// (lit while the trouble stands), the thing in bold, why, and the way out: an
/// amber [primary] key and, under it, a quiet [secondary] one. With neither it
/// only says (Preferenze, with the notifications coming through). [busy] is a
/// write on its way: neither key answers.
class InstrumentNotice extends StatelessWidget {
  const InstrumentNotice({
    super.key,
    required this.label,
    required this.title,
    required this.body,
    this.lamp = false,
    this.primary,
    this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.busy = false,
    this.titleGap = 14,
  });

  final String label;
  final String title;
  final String body;
  final bool lamp;
  final String? primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final bool busy;

  /// Air between the label and the thing in bold: the *Errore* board leaves
  /// more of it (34) than the settings notices do.
  final double titleGap;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.screen,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: StrumentoText.label.copyWith(
                      color: t.soft,
                      height: 1.3,
                    ),
                  ),
                ),
                Lamp(on: lamp),
              ],
            ),
            SizedBox(height: titleGap),
            // a node of its own: the heading is not read as part of the body
            Semantics(
              header: true,
              container: true,
              child: Text(
                title,
                // the board's title measures 22.4 (the name's 21 reads 7 % narrow)
                style: StrumentoText.name.copyWith(
                  color: t.ink,
                  fontSize: 22.4,
                  fontWeight: FontWeight.w700,
                  height: 1.33,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              // the board's body is the soft grey, not the ink dimmed
              style: StrumentoText.detail.copyWith(color: t.soft, height: 1.5),
            ),
            if (primary != null) ...[
              const SizedBox(height: 18),
              BarButton(
                label: primary!,
                wide: true,
                onPressed: busy ? null : onPrimary,
              ),
            ],
            if (secondary != null) ...[
              const SizedBox(height: 10),
              BarButton(
                label: secondary!,
                wide: true,
                tone: BarButtonTone.secondary,
                onPressed: busy ? null : onSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
