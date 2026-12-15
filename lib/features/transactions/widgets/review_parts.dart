import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/review_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// The pieces of the review inbox that no other screen has: the strip of ticks
/// at the foot, the table that sets a draft against the movement it may repeat,
/// the two big choices of an undecided bank transfer, and the rows of the list.

/// One tick for each draft: the one on the screen is tall and dark, an orange
/// one asks for a decision, a pale one has been seen. Each is a touch away from
/// its draft. They share the width they have, so forty drafts still fit.
class TickStrip extends StatelessWidget {
  const TickStrip({
    super.key,
    required this.ticks,
    required this.keyOf,
    this.onSelect,
  });

  final List<TickState> ticks;
  final Key Function(int index) keyOf;
  final ValueChanged<int>? onSelect;

  static const double _slot = 16;
  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    Color colorOf(TickState s) => switch (s) {
      TickState.current => t.ink,
      TickState.lamp || TickState.currentLamp => t.lamp,
      TickState.seen => t.soft.withValues(alpha: 0.3),
      TickState.waiting => t.soft.withValues(alpha: 0.7),
    };
    return LayoutBuilder(
      builder: (context, box) {
        final slot = ticks.isEmpty
            ? _slot
            : (box.maxWidth / ticks.length).clamp(0.0, _slot);
        return SizedBox(
          height: _height,
          width: slot * ticks.length,
          child: Row(
            children: [
              for (var i = 0; i < ticks.length; i++)
                GestureDetector(
                  key: keyOf(i),
                  behavior: HitTestBehavior.opaque,
                  onTap: onSelect == null ? null : () => onSelect!(i),
                  child: SizedBox(
                    width: slot,
                    height: _height,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ColoredBox(
                          color: colorOf(ticks[i]),
                          child: SizedBox(
                            width: 2,
                            height:
                                ticks[i] == TickState.current ||
                                    ticks[i] == TickState.currentLamp
                                ? 22
                                : 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The comparison of a flagged draft with what is already in the account: a row a
/// field, a dot beside the ones that differ, those in ink and the rest quiet.
class CompareTable extends StatelessWidget {
  const CompareTable({
    super.key,
    required this.fromMessage,
    required this.inAccount,
    required this.rows,
    required this.differsKey,
  });

  final String fromMessage;
  final String inAccount;
  final List<
    ({
      CompareField field,
      String label,
      String draft,
      String twin,
      bool differs,
    })
  >
  rows;
  final Key Function(CompareField field) differsKey;

  static const double _labelWidth = 74;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.tile,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: _labelWidth),
                Expanded(child: Text(fromMessage, style: soft)),
                Expanded(child: Text(inAccount, style: soft)),
              ],
            ),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: _labelWidth,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            child: r.differs
                                ? Align(
                                    alignment: Alignment.centerLeft,
                                    child: KeyedSubtree(
                                      key: differsKey(r.field),
                                      child: const Lamp(on: true),
                                    ),
                                  )
                                : null,
                          ),
                          Expanded(child: Text(r.label, style: soft)),
                        ],
                      ),
                    ),
                    for (final v in [r.draft, r.twin])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            v,
                            style: StrumentoText.detail.copyWith(
                              fontWeight: r.differs
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: r.differs ? t.ink : t.soft,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One of the two big choices of an undecided bank transfer: a picture, what it
/// is and what it means. The chosen one is outlined.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.chosen,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: chosen,
      label: '$title, $subtitle',
      excludeSemantics: true,
      onTap: onPressed,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.98,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: t.tile,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: chosen ? t.ink : Colors.transparent,
              width: 2,
            ),
          ),
          child: SizedBox(
            height: 112,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: t.ink),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.value.copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A pill of the "To which account" row: the chosen one is the inverse face.
class AccountChip extends StatelessWidget {
  const AccountChip({
    super.key,
    required this.label,
    required this.chosen,
    required this.onPressed,
  });

  final String label;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: chosen,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.97,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: chosen ? t.keyFace : t.tile,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StrumentoText.control.copyWith(
                    fontWeight: FontWeight.w600,
                    color: chosen ? t.onKey : t.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of "Where I read from": the source and whether it is on.
class SourceRow extends StatelessWidget {
  const SourceRow({
    super.key,
    required this.label,
    required this.state,
    required this.on,
  });

  final String label;
  final String state;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      label: '$label, $state',
      excludeSemantics: true,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StrumentoText.value.copyWith(
                  fontWeight: FontWeight.w400,
                  color: t.ink,
                ),
              ),
            ),
            Text(state, style: StrumentoText.label.copyWith(color: t.soft)),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? t.ink : t.soft.withValues(alpha: 0.5),
              ),
              child: const SizedBox.square(dimension: 8),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of the list: the name, a line under it (where it came from, or what it
/// asks), the amount and, at the end, the key that books it at once or the lamp
/// of a draft that needs a decision. Touching the row opens its card.
class ReviewRow extends StatelessWidget {
  const ReviewRow({
    super.key,
    required this.name,
    required this.line,
    required this.asks,
    required this.amount,
    required this.onOpen,
    this.onApprove,
    this.approveKey,
    this.approveLabel,
  });

  final String name;
  final String line;

  /// The line is a question for the owner: orange, and the end of the row is a lamp.
  final bool asks;
  final String amount;
  final VoidCallback onOpen;

  /// The key that books a ready draft; unused on one that asks.
  final VoidCallback? onApprove;
  final Key? approveKey;
  final String? approveLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 70,
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  onPressed: onOpen,
                  pressedScale: 0.99,
                  builder: (context, pressed) => Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: StrumentoText.value.copyWith(color: t.ink),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              line,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: StrumentoText.label.copyWith(
                                color: asks ? t.lampText : t.soft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        amount,
                        maxLines: 1,
                        style: StrumentoText.value.copyWith(color: t.ink),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 44,
                child: asks
                    ? const Center(child: Lamp(on: true))
                    : Center(
                        child: Semantics(
                          button: true,
                          label: approveLabel,
                          excludeSemantics: true,
                          onTap: onApprove,
                          child: Pressable(
                            key: approveKey,
                            onPressed: onApprove,
                            pressedScale: 0.94,
                            builder: (context, pressed) => DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: t.amber,
                              ),
                              child: SizedBox.square(
                                dimension: 44,
                                child: Icon(
                                  Icons.check,
                                  size: 20,
                                  color: t.onAmber,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        // Cheap divider: a hairline under every row, like the ledger.
        Divider(height: 1, thickness: 1, color: t.soft.withValues(alpha: 0.18)),
      ],
    );
  }
}

/// The toast of the board: an inverse pill floating above the foot (Ignore and
/// Approve are the next touch, so it must not cover them), "Annulla" in amber.
SnackBar reviewSnack(
  BuildContext context,
  String message, {
  VoidCallback? undo,
}) {
  final t = StrumentoTokens.of(context);
  final light = Theme.of(context).brightness == Brightness.light;
  return SnackBar(
    content: Text(
      message,
      style: StrumentoText.text.copyWith(color: t.inverseText),
    ),
    backgroundColor: t.inverseFace,
    behavior: SnackBarBehavior.floating,
    // The ticks and the buttons are 118 high under the screen's edge.
    margin: const EdgeInsets.fromLTRB(14, 0, 14, 132),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    duration: const Duration(seconds: 5),
    action: undo == null
        ? null
        : SnackBarAction(
            label: context.l10n.detUndo,
            // Amber on the dark pill; on the light pill of the dark theme the
            // dark text, amber would not read.
            textColor: light ? t.amber : t.inverseText,
            onPressed: undo,
          ),
  );
}
