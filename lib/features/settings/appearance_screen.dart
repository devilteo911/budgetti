import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart' show euphonicA;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/features/settings/widgets/appearance_selectors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Aspetto: a preview of the instrument in the chosen theme, then brightness,
/// language and the AMOLED switch. The preview is a sample, not the owner's
/// budget: the figure is fixed, the month and the ticks follow [today].
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key, this.today});

  /// The day the preview shows; the clock unless a test says otherwise.
  final DateTime? today;

  static const _sample = 1216;

  /// The board draws the preview's figure between the sheet's (46) and Home's (62).
  static const _previewFigure = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);
    final l10n = context.l10n;
    final t = StrumentoTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = today ?? DateTime.now();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            InstrumentHeader(title: l10n.setAppearance),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: InstrumentDisplay(
                label: l10n.setPreview,
                figure: NumberFormat.decimalPattern(locale).format(_sample),
                unit: '€',
                caption: euphonicA(
                  l10n.setPreviewFree(DateFormat.MMMM(locale).format(day)),
                ),
                figureStyle: StrumentoText.figure.copyWith(
                  fontSize: _previewFigure,
                ),
                footer: TickRuler(
                  count: DateUtils.getDaysInMonth(day.year, day.month),
                  filled: day.day,
                  marker: day.day - 1,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    24,
                    24,
                    MediaQuery.viewPaddingOf(context).bottom + 24,
                  ),
                  children: [
                    _Label(l10n.setBrightness),
                    ThemeModeSelector(
                      value: settings.mode,
                      onChanged: notifier.setMode,
                    ),
                    const SizedBox(height: 11),
                    _Label(l10n.setLanguage),
                    LanguageSelector(
                      value: ref.watch(localeSettingsProvider).language,
                      onChanged: ref
                          .read(localeSettingsProvider.notifier)
                          .setLanguage,
                    ),
                    InstrumentRow(
                      title: l10n.setAmoledBlack,
                      subtitle: l10n.setAmoledBlackSubtitle,
                      toggled: settings.amoled,
                      trailing: InstrumentSwitch(
                        value: settings.amoled,
                        onChanged: null,
                      ),
                      onTap: () => notifier.setAmoled(!settings.amoled),
                      hairline: false,
                      vertical: 11,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 2),
    child: Text(
      text,
      style: StrumentoText.label.copyWith(
        color: StrumentoTokens.of(context).soft,
      ),
    ),
  );
}
