import 'package:budgetti/core/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

/// [value] as an amount field shows it: two decimals, with the separator of the
/// UI language (`Intl.defaultLocale` follows it), so "30,00" in Italian. The
/// fields read either separator back.
String amountText(double value) => value
    .toStringAsFixed(2)
    .replaceAll('.', NumberFormat.decimalPattern().symbols.DECIMAL_SEP);

/// Digits and one decimal separator, a dot or a comma; any other edit (a
/// letter, a sign, a second separator) is refused and the field keeps its text.
final amountInputFormatter = TextInputFormatter.withFunction(
  (old, value) => RegExp(r'^\d*[.,]?\d*$').hasMatch(value.text) ? value : old,
);

class AmountHeroField extends StatelessWidget {
  final TextEditingController controller;
  final String currencySymbol;
  final String type;

  /// Raise the keyboard as the sheet opens.
  final bool autofocus;

  const AmountHeroField({
    super.key,
    required this.controller,
    required this.currencySymbol,
    required this.type,
    this.autofocus = false,
  });

  Color _typeColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (type) {
      'expense' => scheme.error,
      'income' => scheme.primary,
      _ => scheme.tertiary,
    };
  }

  String _kicker(BuildContext context) => switch (type) {
        'expense' => context.l10n.txYouSpent,
        'income' => context.l10n.txYouReceived,
        _ => context.l10n.txYouTransferred,
      }.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _typeColor(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _kicker(context),
            style: GoogleFonts.jetBrainsMono(
              color: scheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                currencySymbol,
                style: GoogleFonts.jetBrainsMono(
                  color: scheme.onSurfaceVariant,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  autofocus: autofocus,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [amountInputFormatter],
                  cursorColor: color,
                  style: GoogleFonts.jetBrainsMono(
                    color: color,
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.8,
                    height: 1.0,
                  ),
                  decoration: InputDecoration(
                    hintText: amountText(0),
                    hintStyle: GoogleFonts.jetBrainsMono(
                      color: color.withValues(alpha: 0.22),
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.8,
                      height: 1.0,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                    filled: false,
                    errorStyle: GoogleFonts.jetBrainsMono(
                      color: scheme.error,
                      fontSize: 11,
                      letterSpacing: 1.0,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.txEnterAmount;
                    }
                    final sanitized = value.replaceAll(',', '.');
                    if (double.tryParse(sanitized) == null) {
                      return context.l10n.txInvalidAmount;
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
