import 'dart:math' as math;

import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The pieces of the Partita IVA boards: the page (grey head, white sheet), the
/// day ruler of the display, the three-line tile, the receipt, the stacked bar
/// and the limit's bar. They draw what `piva_rules.dart` returns and decide
/// nothing.

/// The margin of the text on the sheet, the boards' 26.
const double kPivaMargin = 26;

/// A figure to the cent as the boards draw it: the whole part big, the cents
/// small after it (",26"); a whole sum has none ("50.100"), and a negative one
/// has the real minus in [sign].
({String sign, String whole, String? cents}) pivaFigure(
  NumberFormat c,
  double v,
) {
  final plain = plainMoney(c, v.abs());
  final cut = plain.lastIndexOf(c.symbols.DECIMAL_SEP);
  final cents = plain.substring(cut);
  return (
    sign: (v * 100).round() < 0 ? '−' : '',
    whole: plain.substring(0, cut),
    cents: cents.replaceAll('0', '') == c.symbols.DECIMAL_SEP ? null : cents,
  );
}

/// The year ruler of Compensi and Stima: the years from the opening one to this
/// one (`pivaYears`), the chosen one heavier; a touch or a swipe changes
/// [pivaYearProvider].
class PivaYearRuler extends ConsumerWidget {
  const PivaYearRuler({super.key, required this.startYear, required this.now});

  final int startYear;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(pivaYearProvider);
    final notifier = ref.read(pivaYearProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(kPivaMargin, 9, kPivaMargin, 0),
      child: MonthRuler(
        months: [for (final y in pivaYears(year, startYear, now)) DateTime(y)],
        selected: DateTime(year),
        nameOf: (m, _) => '${m.year}',
        fullOf: (m, _) => '${m.year}',
        onSelect: (m) => notifier.set(m.year),
        onStep: (d) => notifier.set(stepPivaYear(year, d, startYear, now)),
      ),
    );
  }
}

/// A tab's page: [head] on the grey body (a display, tiles, a ruler), then the
/// white sheet laid under it and filling what is left of the screen. All of it
/// scrolls together.
class PivaPage extends StatelessWidget {
  const PivaPage({super.key, this.head = const [], required this.sheet});

  /// What a test finds the sheet by.
  static const sheetKey = Key('piva-sheet');

  final List<Widget> head;
  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: Column(children: head)),
        SliverFillRemaining(
          hasScrollBody: false,
          child: DecoratedBox(
            key: sheetKey,
            decoration: BoxDecoration(
              color: t.sheet,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                kPivaMargin,
                20,
                kPivaMargin,
                24 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: sheet,
            ),
          ),
        ),
      ],
    );
  }
}

/// The scale of the display: a tick a day of the month, the ones up to today
/// dark, today and the deadline taller (the deadline in the lamp's orange, with
/// its day under it), the rest pale. The end labels give way to a mark that
/// would stand on them. A picture: the caption above says the same in words.
class PivaDayRuler extends StatelessWidget {
  const PivaDayRuler({
    super.key,
    required this.ruler,
    required this.todayLabel,
    required this.locale,
  });

  /// The tick of a day, so tests can read its colour and height.
  static Key tickKey(int day) => ValueKey('piva-day-$day');

  static const double _tick = 9;
  static const double _tall = 17;
  static const double _labels = 24;

  final DayRuler ruler;

  /// "oggi".
  final String todayLabel;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final r = ruler;
    final label = StrumentoText.label.copyWith(color: t.soft);
    final mark = StrumentoText.label.copyWith(
      color: t.ink,
      fontWeight: FontWeight.w700,
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: _tall + 6 + _labels,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            // the centre of a day's tick
            double x(int day) => 0.75 + (day - 1) * (w - 1.5) / (r.days - 1);
            final due = r.due;
            final today = r.today;
            Widget tick(int day) {
              final isDue = day == due;
              final isToday = day == today;
              final tall = isDue || isToday;
              final width = isDue ? 2.5 : (isToday ? 2.0 : 1.5);
              return Positioned(
                left: x(day) - width / 2,
                top: tall ? 0 : _tall - _tick,
                child: ColoredBox(
                  key: tickKey(day),
                  color: isDue
                      ? (r.dueLit ? t.lamp : t.ink)
                      : today != null && day <= today
                      ? t.ink
                      : t.soft.withValues(alpha: 0.3),
                  child: SizedBox(width: width, height: tall ? _tall : _tick),
                ),
              );
            }

            final top = _tall + 6;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                for (var d = 1; d <= r.days; d++) tick(d),
                if (r.showFirst)
                  Positioned(
                    left: 0,
                    top: top,
                    child: Text(
                      DateFormat.MMMd(
                        locale,
                      ).format(DateTime(r.month.year, r.month.month, 1)),
                      style: label,
                    ),
                  ),
                if (r.showLast)
                  Positioned(
                    right: 0,
                    top: top,
                    child: Text('${r.days}', style: label),
                  ),
                if (today != null)
                  Positioned(
                    right: math.max(0, w - x(today) - 3),
                    top: top,
                    child: Text(todayLabel, style: mark),
                  ),
                if (due != null && due != today)
                  Positioned(
                    left: (x(due) - 20).clamp(0.0, math.max(0.0, w - 40)),
                    width: 40,
                    top: top,
                    child: Text(
                      '$due',
                      textAlign: TextAlign.center,
                      style: mark,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A readout on the grey body, three lines: a label, a value, what it is made
/// of. Not a key: it takes no touch. [lit] writes the value in the lamp's text
/// colour (something late).
class PivaFigureTile extends StatelessWidget {
  const PivaFigureTile({
    super.key,
    required this.label,
    required this.value,
    required this.sub,
    this.lit = false,
  });

  final String label;
  final String value;
  final String sub;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, maxLines: 1, style: style),
    );
    final soft = StrumentoText.label.copyWith(color: t.soft, height: 1.3);
    return Semantics(
      label: '$label, $value, $sub',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.tile,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(label, soft),
              // 4 and 2: the board's tile is 87.5 tall (Geist's line is 1.3 em)
              const SizedBox(height: 4),
              line(
                value,
                StrumentoText.name.copyWith(
                  color: lit ? t.lampText : t.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              line(sub, soft),
            ],
          ),
        ),
      ),
    );
  }
}

/// The figure of every Partita IVA display: the kit's 62 a hair larger (63) and
/// tracked at -5 %, not Rate's 72 (measured on the boards: "1.240,00" is 217 to
/// 222 px wide on *Prima le scadenze* / *Una scadenza*, "41.000" 178 on *L'anno
/// prima*, which 63 reproduces within 2 px).
final pivaDisplayFigure = StrumentoText.figure.copyWith(
  fontSize: 63,
  letterSpacing: -3.15,
);

/// What a deadline row says, as the board sets it: 14 and 12.5 where the kit's
/// row is 16 and 14 (measured on "Poi, nel 2027" and "Tutte le scadenze": the
/// kit's reads 12 % large).
///
/// `height: 1.3` is Geist's own line: without it a `Text` inherits Material 3's
/// 1.43 from the default style and every row stands 3 dp taller than the board.
TextStyle pivaRowTitle(StrumentoTokens t, {Color? color}) =>
    StrumentoText.value.copyWith(
      color: color ?? t.ink,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.3,
    );
TextStyle pivaRowSub(StrumentoTokens t) =>
    StrumentoText.detail.copyWith(color: t.soft, fontSize: 12.5, height: 1.3);

/// The mark in front of a deadline (see [DeadlineSign]): the lamp, a filled dot,
/// a hollow one, a dashed one, a check. Decoration: the row's words say the same.
class PivaSignMark extends StatelessWidget {
  const PivaSignMark(this.sign, {super.key});

  final DeadlineSign sign;

  static const double _size = 11;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: switch (sign) {
          DeadlineSign.lit => const Center(child: Lamp(on: true)),
          DeadlineSign.official => DecoratedBox(
            decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
          ),
          DeadlineSign.estimate => DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: t.ink, width: 1.5),
            ),
          ),
          DeadlineSign.unrecorded => CustomPaint(painter: _DashedRing(t.soft)),
          DeadlineSign.paid => OverflowBox(
            maxWidth: 16,
            maxHeight: 16,
            child: Icon(Icons.check, size: 16, color: t.soft),
          ),
        },
      ),
    );
  }
}

class _DashedRing extends CustomPainter {
  _DashedRing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final rect = (Offset.zero & size).deflate(0.6);
    const dashes = 9;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        rect,
        i * 2 * math.pi / dashes,
        math.pi / dashes,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.color != color;
}

/// A receipt: a line a row, the sign of the operation in its own column, the
/// amount at the right; a total is bold with a heavier rule above it.
/// [label] names a row, [currency] writes its amount.
class PivaReceipt extends StatelessWidget {
  const PivaReceipt({
    super.key,
    required this.rows,
    required this.label,
    required this.currency,
  });

  final List<ReceiptRow> rows;
  final String Function(ReceiptRow row) label;
  final NumberFormat currency;

  /// What a test finds a row by.
  static Key rowKey(ReceiptKind kind) => ValueKey('receipt-${kind.name}');

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final hair = t.soft.withValues(alpha: 0.2);
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          MergeSemantics(
            child: DecoratedBox(
              key: rowKey(rows[i].kind),
              decoration: BoxDecoration(
                border: Border(
                  top: i == 0
                      ? BorderSide.none
                      : rows[i].rule
                      ? BorderSide(color: t.ink, width: 1.5)
                      : BorderSide(color: hair),
                ),
              ),
              child: SizedBox(
                height: 35,
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        rows[i].sign,
                        style: StrumentoText.detail.copyWith(color: t.soft),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        label(rows[i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.detail.copyWith(
                          color: t.ink,
                          fontWeight: rows[i].bold
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      plainMoney(currency, rows[i].amount),
                      style: StrumentoText.detail.copyWith(
                        color: t.ink,
                        fontWeight: rows[i].bold
                            ? FontWeight.w700
                            : FontWeight.w600,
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

/// The three steps of the grey, darkest first: the ink, the mid grey and the pale
/// one; [muted] is the same three one step lighter (an estimate that is
/// provisional until the missing year is answered).
List<Color> pivaSteps(StrumentoTokens t, {bool muted = false}) => muted
    ? [
        t.soft.withValues(alpha: 0.72),
        t.soft.withValues(alpha: 0.35),
        t.soft.withValues(alpha: 0.15),
      ]
    : [t.ink, t.soft.withValues(alpha: 0.72), t.soft.withValues(alpha: 0.35)];

/// The estimate as one bar and its key: what stays with the owner, the
/// contributions, the tax, each a share of the compensi, each a row of the
/// legend with its amount.
class PivaStack extends StatelessWidget {
  const PivaStack({
    super.key,
    required this.stack,
    required this.names,
    required this.currency,
    this.muted = false,
  });

  final NetStack stack;

  /// The three names: stays, contributions, tax.
  final List<String> names;
  final NumberFormat currency;
  final bool muted;

  /// What a test finds the bar's parts by.
  static Key partKey(int i) => ValueKey('piva-stack-$i');

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final steps = pivaSteps(t, muted: muted);
    final shares = [stack.netShare, stack.contributionsShare, stack.taxShare];
    final amounts = [stack.net, stack.contributions, stack.tax];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 14,
          child: Row(
            // stretch: a child-less box in a Row is laid out at no height at all
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++)
                if (shares[i] > 0) ...[
                  if (i > 0 && shares.take(i).any((s) => s > 0))
                    const SizedBox(width: 2),
                  Expanded(
                    flex: math.max(1, (shares[i] * 1000).round()),
                    child: DecoratedBox(
                      key: partKey(i),
                      decoration: BoxDecoration(
                        color: steps[i],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < 3; i++)
          MergeSemantics(
            child: SizedBox(
              height: 28,
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: steps[i],
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const SizedBox.square(dimension: 10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      names[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.detail.copyWith(
                        color: muted ? t.soft : t.ink,
                      ),
                    ),
                  ),
                  Text(
                    plainMoney(currency, amounts[i]),
                    style: StrumentoText.detail.copyWith(
                      color: muted ? t.soft : t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A key of a chart: a rounded square and a word.
class PivaKey extends StatelessWidget {
  const PivaKey({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
          child: const SizedBox.square(dimension: 10),
        ),
        const SizedBox(width: 7),
        Text(text, style: StrumentoText.label.copyWith(color: t.soft)),
      ],
    );
  }
}

/// The limit of the regime: the title and what is left at the right, a bar from
/// 0 to the limit with a tick at its end, the two ends named, and the note on
/// what happens past 85.000 and 100.000.
class PivaLimit extends StatelessWidget {
  const PivaLimit({
    super.key,
    required this.title,
    required this.status,
    required this.limitText,
    required this.fill,
    required this.over,
    required this.note,
  });

  /// What a test finds the bar's fill by.
  static const fillKey = Key('piva-limit-fill');

  final String title;

  /// "mancano 34.900 €", or "oltre il limite di 5.001 €".
  final String status;

  /// "85.000", at the end of the bar.
  final String limitText;
  final double fill;
  final bool over;
  final String note;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final small = StrumentoText.label.copyWith(color: t.soft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StrumentoText.text.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              status,
              style: StrumentoText.detail.copyWith(
                color: over ? t.lampText : t.soft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 16,
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.soft.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const SizedBox(height: 6),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 5,
                  width: fill * box.maxWidth,
                  child: DecoratedBox(
                    key: fillKey,
                    decoration: BoxDecoration(
                      color: t.ink,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const SizedBox(height: 6),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: ColoredBox(
                    color: t.ink,
                    child: const SizedBox(width: 2, height: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: Text('0', style: small)),
            Text(limitText, style: small),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          note,
          style: StrumentoText.detail.copyWith(color: t.soft, height: 1.4),
        ),
      ],
    );
  }
}

/// The card of a missing figure, on the grey body where the year ruler would be:
/// a label with the lamp lit, what is missing in bold, why, and the two ways out
/// (the amber one writes the figure, the grey one lets the ledger stand).
class PivaMissingCard extends StatelessWidget {
  const PivaMissingCard({
    super.key,
    required this.label,
    required this.title,
    required this.body,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    this.busy = false,
  });

  final String label;
  final String title;
  final String body;
  final String primary;
  final VoidCallback onPrimary;
  final String secondary;
  final VoidCallback onSecondary;

  /// The write is on its way: neither button answers.
  final bool busy;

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
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ),
                const Lamp(on: true),
              ],
            ),
            const SizedBox(height: 14),
            // a node of its own: the heading is not read as part of the body
            Semantics(
              header: true,
              container: true,
              child: Text(
                title,
                style: StrumentoText.name.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                  height: 1.33,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: StrumentoText.detail.copyWith(
                color: t.ink.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            BarButton(
              label: primary,
              wide: true,
              onPressed: busy ? null : onPrimary,
            ),
            const SizedBox(height: 10),
            BarButton(
              label: secondary,
              wide: true,
              tone: BarButtonTone.secondary,
              onPressed: busy ? null : onSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
