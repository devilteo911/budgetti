import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The cents of a big figure against its whole part: 28 where the Home's is 62.
const centsRatio = 28 / 62;

/// `12.480,32`: the figure with its cents and no currency, for a figure that
/// draws the currency apart ([MoneyFigure]) or leaves it out (a row of a list).
String plainMoney(NumberFormat c, double v) => NumberFormat.currency(
  locale: c.locale,
  symbol: '',
  decimalDigits: 2,
).format(v).trim();

/// `2.584`: whole euros, no currency, for a sentence that says it once.
String bareMoney(NumberFormat c, double v) {
  final s = NumberFormat.decimalPatternDigits(
    locale: c.locale,
    decimalDigits: 0,
  ).format(v);
  // a minus sign, not the hyphen; a negative that rounds to nothing is a zero
  return s == '-0' ? '0' : s.replaceFirst('-', '−');
}

/// `3.800 €`: whole euros with the currency, where the locale puts it.
String wholeMoney(NumberFormat c, double v) => NumberFormat.currency(
  locale: c.locale,
  symbol: c.currencySymbol,
  decimalDigits: 0,
).format(v);

/// A sum on the page's display: the whole part large, the cents and the
/// currency small beside it (the currency where the locale puts it: after in
/// Italian, before in English). A negative sum opens with a minus sign, not a
/// hyphen; with [signed] a positive one opens with a plus. Reads as the sum
/// formatted whole. No [value] is a figure with no data: dashes, never a zero.
class MoneyFigure extends StatelessWidget {
  const MoneyFigure({
    super.key,
    required this.currency,
    required this.value,
    this.size,
    this.signed = false,
  });

  final NumberFormat currency;
  final double? value;

  /// The whole part's size; the figure's (62) unless the screen asks for less.
  final double? size;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final v = value;
    final sep = currency.symbols.DECIMAL_SEP;
    final plain = v == null ? '—$sep—' : plainMoney(currency, v);
    final cut = plain.lastIndexOf(sep);
    var whole = plain.substring(0, cut);
    // the sign leads the whole figure, the currency (in English) after it
    var sign = signed && v != null && v > 0 ? '+' : '';
    if (whole.startsWith('-')) {
      sign = '\u2212';
      whole = whole.substring(1);
    }
    var big = StrumentoText.figure.copyWith(
      color: v == null ? t.soft.withValues(alpha: 0.35) : t.ink,
      height: 1,
    );
    if (size != null) big = big.copyWith(fontSize: size);
    final small = big.copyWith(fontSize: big.fontSize! * centsRatio);
    final symbol = currency.currencySymbol;
    final before = currency.positivePrefix.trim().isNotEmpty;
    return Semantics(
      label: v == null ? '' : currency.format(v),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (sign.isNotEmpty) Text(sign, style: big),
            if (before) Text(symbol, style: small),
            Text(whole, style: big),
            Text(
              before ? plain.substring(cut) : '${plain.substring(cut)} $symbol',
              style: small,
            ),
          ],
        ),
      ),
    );
  }
}
