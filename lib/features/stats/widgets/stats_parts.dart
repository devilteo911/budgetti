import 'package:budgetti/core/stats_rules.dart'
    show BreakdownRow, MonthFlow, StatsFlow;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The margin of the text on the sheet, the boards' 26.
const double kStatsMargin = 26;

/// The title of a block of the sheet ("Andamento", "Ultimi dodici mesi").
TextStyle statsSectionStyle(StrumentoTokens t) =>
    StrumentoText.text.copyWith(color: t.ink, fontWeight: FontWeight.w700);

/// The narrow name of a month, `G` for gennaio.
String monthLetter(DateTime month, String locale) =>
    DateFormat.MMMM(locale).format(month).substring(0, 1).toUpperCase();

/// `−630`, `+630`, `630`: whole euros, a real minus sign, the plus only when
/// [plus] asks for it. [v] is rounded to the euro first.
String signedWhole(NumberFormat c, double v, {bool plus = false}) {
  final r = v.round();
  final body = bareMoney(c, r.abs().toDouble());
  return r < 0 ? '−$body' : (plus && r > 0 ? '+$body' : body);
}

/// `185 €` / `€185`, minus first for a negative one.
String signedWholeMoney(NumberFormat c, double v) {
  final r = v.round();
  return '${r < 0 ? '−' : ''}${wholeMoney(c, r.abs().toDouble())}';
}

/// The figure on the sheet, bare (no panel, no lamp dot: the board's Statistiche
/// reads straight off the sheet): a label, the figure at 46 with its currency
/// small beside it (after in Italian, before in English; the [sign] first), a
/// bold [title] and a [caption] under. No [figure] is dashes in the pale of an
/// instrument that is off, never a zero.
class StatsReading extends StatelessWidget {
  const StatsReading({
    super.key,
    required this.label,
    required this.figure,
    required this.currency,
    this.sign = '',
    this.caption,
    this.title,
    this.footer,
    this.figureSize = 46,
    this.fraction,
    this.muted = false,
  });

  /// What a test finds the figure by.
  static const figureKey = Key('stats-figure');

  final String label;
  final String? figure;
  final String sign;
  final NumberFormat currency;
  final String? caption;
  final String? title;
  final Widget? footer;

  /// The figure's size: the month's sheet reads at 46, a category's at 54.
  final double figureSize;

  /// The cents, small after the whole part (",26"): a figure to the cent.
  final String? fraction;

  /// A figure that is only provisional: drawn in the soft grey, not the ink.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final before = currency.positivePrefix.trim().isNotEmpty;
    // the sheet's figure (46), tight as the boards draw it
    final big = StrumentoText.figureSheet.copyWith(
      fontSize: figureSize,
      letterSpacing: -0.05 * figureSize,
      height: 1,
      color: figure == null
          ? t.soft.withValues(alpha: 0.35)
          : muted
          ? t.soft
          : t.ink,
    );
    final unit = StrumentoText.name.copyWith(
      color: t.soft,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    );
    final symbol = currency.currencySymbol;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: StrumentoText.label.copyWith(color: t.soft)),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            // one run of text, so the small currency sits on the figure's baseline
            child: Text.rich(
              key: figureKey,
              maxLines: 1,
              TextSpan(
                style: big,
                children: [
                  if (figure != null && sign.isNotEmpty) TextSpan(text: sign),
                  if (before) TextSpan(text: symbol, style: unit),
                  TextSpan(text: figure ?? '––,––'),
                  if (figure != null && fraction != null)
                    TextSpan(text: fraction, style: unit),
                  if (!before) TextSpan(text: '\u00A0$symbol', style: unit),
                ],
              ),
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: 14),
            Text(
              title!,
              style: StrumentoText.name.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (caption != null) ...[
            const SizedBox(height: 6),
            Text(
              caption!,
              // the kit's caption size: the Anno sentence still fits one line at 384 dp
              style: StrumentoText.label.copyWith(
                color: t.ink.withValues(alpha: 0.8),
              ),
            ),
          ],
          if (footer != null) ...[const SizedBox(height: 26), footer!],
        ],
      ),
    );
  }
}

/// A readout: a label and a value in a tile. Not a key: it takes no touch. A
/// [lamp] of `true` or `false` puts the lamp at its corner, lit or out.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.lamp,
  });

  final String label;
  final String value;
  final bool? lamp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      label: '$label, $value',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.sheetTile,
          borderRadius: BorderRadius.circular(22),
        ),
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  // a long month ("Su novembre") shrinks instead of being cut
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: StrumentoText.label.copyWith(color: t.soft),
                    ),
                  ),
                ),
                if (lamp != null)
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Lamp(on: lamp!),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: StrumentoText.name.copyWith(
                        color: t.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StatTiles extends StatelessWidget {
  const StatTiles({super.key, required this.tiles});

  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < tiles.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: tiles[i]),
      ],
    ],
  );
}

/// The title of a section and a switch at its right (a two-word groove).
class SectionSwitch<T extends Object> extends StatelessWidget {
  const SectionSwitch({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.width = 190,
  });

  final String title;
  final List<({T value, String label})> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Row(
      children: [
        Expanded(child: Text(title, style: statsSectionStyle(t))),
        SizedBox(
          width: width,
          child: InstrumentSegments<T>(
            options: options,
            value: value,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// A line of [text] with the lamp before it, lit or out.
class LampLine extends StatelessWidget {
  const LampLine({super.key, required this.text, required this.lit});

  final String text;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Row(
      children: [
        Lamp(on: lit),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: StrumentoText.text.copyWith(color: t.ink)),
        ),
      ],
    );
  }
}

/// The rows of "Dove sono andati": an icon disc, the name, its share and its
/// amount, and a bar on one scale (the dark part, a tick at the budget, the
/// part beyond it in the lamp's orange). Told apart by icon and name only.
/// A row opens its category when [onOpen] is given; tags are not a place.
class BreakdownList extends StatelessWidget {
  const BreakdownList({
    super.key,
    required this.rows,
    required this.iconOf,
    required this.currency,
    this.onOpen,
  });

  final List<BreakdownRow> rows;
  final IconData Function(String name) iconOf;
  final NumberFormat currency;
  final ValueChanged<String>? onOpen;

  /// What a test finds a row by, and the part of its bar beyond the budget.
  static Key rowKey(String name) => ValueKey('breakdown-$name');
  static Key overKey(String name) => ValueKey('bar-over-$name');

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      children: [
        for (final r in rows)
          Semantics(
            button: onOpen != null,
            label: '${r.name}, ${r.percent}%, ${bareMoney(currency, r.amount)}',
            excludeSemantics: true,
            onTap: onOpen == null ? null : () => onOpen!(r.name),
            child: Pressable(
              key: rowKey(r.name),
              onPressed: onOpen == null ? null : () => onOpen!(r.name),
              pressedScale: 0.99,
              builder: (context, pressed) => SizedBox(
                height: 53,
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.07),
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 36,
                        child: Icon(iconOf(r.name), size: 17, color: t.ink),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: StrumentoText.value.copyWith(
                                    color: t.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${r.percent}%',
                                style: StrumentoText.label.copyWith(
                                  color: t.soft,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                bareMoney(currency, r.amount),
                                maxLines: 1,
                                style: StrumentoText.value.copyWith(
                                  color: t.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _Bar(row: r),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.row});

  final BreakdownRow row;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    const thick = 5.0;
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.soft.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(thick / 2),
                  ),
                  child: const SizedBox(height: thick),
                ),
              ),
              Positioned(
                left: 0,
                top: 4,
                width: row.fill * w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.ink,
                    borderRadius: BorderRadius.circular(thick / 2),
                  ),
                  child: const SizedBox(height: thick),
                ),
              ),
              if (row.over > 0)
                Positioned(
                  left: row.fill * w,
                  top: 4,
                  width: row.over * w,
                  child: DecoratedBox(
                    key: BreakdownList.overKey(row.name),
                    decoration: BoxDecoration(
                      color: t.lamp,
                      borderRadius: BorderRadius.circular(thick / 2),
                    ),
                    child: const SizedBox(height: thick),
                  ),
                ),
              if (row.tick != null)
                Positioned(
                  left: row.tick! * w - 1,
                  top: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: t.ink),
                    child: const SizedBox(width: 2, height: 14),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The key of the bars: a tick is the budget, the orange is what is beyond it.
class BreakdownLegend extends StatelessWidget {
  const BreakdownLegend({super.key, required this.budget, required this.over});

  final String budget;
  final String over;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final style = StrumentoText.label.copyWith(color: t.soft);
    Widget mark(Widget m, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        m,
        const SizedBox(width: 7),
        Text(text, style: style),
      ],
    );
    return Row(
      children: [
        mark(
          DecoratedBox(
            decoration: BoxDecoration(color: t.ink),
            child: const SizedBox(width: 2, height: 12),
          ),
          budget,
        ),
        const SizedBox(width: 18),
        mark(
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.lamp,
              borderRadius: BorderRadius.circular(3),
            ),
            child: const SizedBox(width: 12, height: 6),
          ),
          over,
        ),
      ],
    );
  }
}

/// The legend of the year chart: which side is what, and the loss dot.
class FlowLegend extends StatelessWidget {
  const FlowLegend({super.key, required this.flow, required this.l10n});

  final StatsFlow flow;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final style = StrumentoText.label.copyWith(color: t.soft, fontSize: 12);
    Widget mark(Color c, String text, {bool dot = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c,
            shape: dot ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: dot ? null : BorderRadius.circular(3),
          ),
          child: SizedBox.square(dimension: dot ? 8 : 10),
        ),
        const SizedBox(width: 6),
        Text(text, style: style),
      ],
    );
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        if (flow != StatsFlow.expenses)
          mark(t.soft.withValues(alpha: 0.72), l10n.statsLegendIn),
        if (flow != StatsFlow.income) mark(t.ink, l10n.statsLegendOut),
        if (flow == StatsFlow.net)
          mark(t.lamp, l10n.statsLegendLoss, dot: true),
      ],
    );
  }
}

/// The year as a table, newest month first, the mean month at the foot.
class MonthTable extends StatelessWidget {
  const MonthTable({
    super.key,
    required this.flows,
    required this.average,
    required this.currency,
    required this.locale,
    required this.monthLabel,
    required this.incomeLabel,
    required this.expenseLabel,
    required this.netLabel,
    required this.averageLabel,
  });

  final List<MonthFlow> flows;
  final ({double income, double expense, double net}) average;
  final NumberFormat currency;
  final String locale;
  final String monthLabel;
  final String incomeLabel;
  final String expenseLabel;
  final String netLabel;
  final String averageLabel;

  /// What a test finds the row of a month, and the mean row, by.
  static Key rowKey(int month) => ValueKey('table-row-$month');
  static const averageKey = Key('table-row-average');

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    Widget cell(String text, double width, TextStyle style) => SizedBox(
      width: width,
      child: Text(text, textAlign: TextAlign.right, maxLines: 1, style: style),
    );
    Widget row(
      Key? key,
      String name,
      String inc,
      String exp,
      String net, {
      bool bold = false,
    }) {
      final body = StrumentoText.value.copyWith(
        color: bold ? t.ink : t.soft,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        fontSize: 15,
      );
      final strong = StrumentoText.value.copyWith(
        color: t.ink,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      );
      return DecoratedBox(
        key: key,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
          ),
        ),
        child: SizedBox(
          height: 42,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  style: strong.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              cell(inc, 62, body),
              cell(exp, 70, body),
              cell(net, 78, strong),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
            ),
          ),
          child: SizedBox(
            height: 32,
            child: Row(
              children: [
                Expanded(child: Text(monthLabel, style: soft)),
                cell(incomeLabel, 62, soft),
                cell(expenseLabel, 70, soft),
                cell(netLabel, 78, soft),
              ],
            ),
          ),
        ),
        for (final f in flows.reversed)
          row(
            rowKey(f.month.month),
            toBeginningOfSentenceCase(
              DateFormat.MMMM(locale).format(f.month),
              locale,
            ),
            bareMoney(currency, f.income),
            bareMoney(currency, f.expense),
            signedWhole(currency, f.net, plus: true),
          ),
        row(
          averageKey,
          averageLabel,
          bareMoney(currency, average.income),
          bareMoney(currency, average.expense),
          signedWhole(currency, average.net, plus: true),
          bold: true,
        ),
      ],
    );
  }
}

/// The note under the tags, in a tile of its own.
class StatsNote extends StatelessWidget {
  const StatsNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheetTile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Text(
          text,
          style: StrumentoText.detail.copyWith(color: t.soft, height: 1.45),
        ),
      ),
    );
  }
}
