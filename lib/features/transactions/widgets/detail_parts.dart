import 'package:budgetti/core/detail_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The pieces of the transaction's detail that are plain drawing: the bar of a
/// shared expense, the ticks of a plan, the pager at the foot, the tag chips.

/// The bar of a shared expense: the owner's part, what came back and, as an
/// empty outline, what is missing. Never orange: an open reimbursement is not an
/// alarm. [parts] are euros; the segments are as wide as their cents.
class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.parts,
    this.receivedColor,
    this.thickness = height,
  });

  final ({double own, double received, double missing, double surplus}) parts;

  /// What came back, in ink on the screen that has no part of its own to tell it
  /// from (Da ricevere); null is the page's mid grey.
  final Color? receivedColor;

  static const height = 12.0;

  /// The page's bar is [height] high; a row of a list has a thinner one.
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    int flexOf(double v) => (v * 100).round();
    final segments = [
      (flexOf(parts.own), t.ink, false),
      (flexOf(parts.received), receivedColor ?? t.soft, false),
      (flexOf(parts.missing), t.ink, true),
    ].where((s) => s.$1 > 0).toList();
    return SizedBox(
      height: thickness,
      child: Row(
        // A segment has no child to give it a height: it takes the bar's.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              flex: segments[i].$1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: segments[i].$3 ? null : segments[i].$2,
                  border: segments[i].$3
                      ? Border.all(color: segments[i].$2, width: 1.5)
                      : null,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(i == 0 ? thickness / 2 : 2),
                    right: Radius.circular(
                      i == segments.length - 1 ? thickness / 2 : 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The three figures under the bar, each with the marker of its segment.
class ShareLegend extends StatelessWidget {
  const ShareLegend({
    super.key,
    required this.parts,
    required this.currency,
    required this.yours,
    required this.received,
    required this.missing,
  });

  final ({double own, double received, double missing, double surplus}) parts;
  final NumberFormat currency;
  final String yours;
  final String received;
  final String missing;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    Widget column(String label, double value, Color color, bool hollow) =>
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: hollow ? null : color,
                        border: hollow
                            ? Border.all(color: color, width: 1.5)
                            : null,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: StrumentoText.label.copyWith(
                      color: t.soft,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                plainMoney(currency, value),
                style: StrumentoText.value.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        column(yours, parts.own, t.ink, false),
        column(received, parts.received, t.soft, false),
        column(missing, parts.missing, t.ink, true),
      ],
    );
  }
}

/// One tick a rate of a plan: tall and dark for one tied to a movement, an
/// outline for one the calendar says is paid with no movement, short and pale
/// for one still to come.
class RataTicksBar extends StatelessWidget {
  const RataTicksBar({super.key, required this.ticks});

  final List<RataTick> ticks;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final tick in ticks)
            SizedBox(
              width: 4,
              height: tick == RataTick.future ? 20 : 30,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: switch (tick) {
                    RataTick.linked => t.ink,
                    RataTick.unlinked => null,
                    RataTick.future => t.soft.withValues(alpha: 0.28),
                  },
                  border: tick == RataTick.unlinked
                      ? Border.all(color: t.ink, width: 1.2)
                      : null,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A tag: a quiet pill on the sheet, the inverse face while it is on.
class DetailChip extends StatelessWidget {
  const DetailChip({
    super.key,
    required this.label,
    required this.on,
    required this.onPressed,
  });

  final String label;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: on,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.97,
        builder: (context, pressed) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: on ? t.inverseFace : t.sheetTile,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Text(
                  label,
                  style: StrumentoText.detail.copyWith(
                    fontWeight: FontWeight.w500,
                    color: on ? t.inverseText : t.ink,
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

/// The foot of the page: the previous and the next transaction, and where this
/// one stands ("2 di 41"). A swipe does the same.
class PagerRow extends StatelessWidget {
  const PagerRow({
    super.key,
    required this.previous,
    required this.next,
    required this.position,
    required this.previousLabel,
    required this.nextLabel,
    this.onPrevious,
    this.onNext,
  });

  final String? previous;
  final String? next;
  final String position;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          RoundKey(
            icon: Icons.chevron_left,
            label: previousLabel,
            size: 40,
            tone: RoundKeyTone.light,
            onPressed: onPrevious,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              previous ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: soft,
            ),
          ),
          Text(position, style: soft),
          Expanded(
            child: Text(
              next ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: soft,
            ),
          ),
          const SizedBox(width: 10),
          RoundKey(
            icon: Icons.chevron_right,
            label: nextLabel,
            size: 40,
            tone: RoundKeyTone.light,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
