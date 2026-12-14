import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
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
                caption: l10n.setPreviewFree(DateFormat.MMMM(locale).format(day)),
                figureStyle: StrumentoText.figure.copyWith(fontSize: 52),
                footer: TickRuler(
                  count: DateUtils.getDaysInMonth(day.year, day.month),
                  filled: day.day,
                  marker: day.day - 1,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.viewPaddingOf(context).bottom + 24),
                  children: [
                    _Label(l10n.setBrightness),
                    ThemeModeSelector(value: settings.mode, onChanged: notifier.setMode),
                    const SizedBox(height: 14),
                    _Label(l10n.setLanguage),
                    LanguageSelector(
                      value: ref.watch(localeSettingsProvider).language,
                      onChanged: ref.read(localeSettingsProvider.notifier).setLanguage,
                    ),
                    const SizedBox(height: 18),
                    MergeSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => notifier.setAmoled(!settings.amoled),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l10n.setAmoledBlack, style: StrumentoText.value.copyWith(color: t.ink)),
                                  const SizedBox(height: 2),
                                  Text(l10n.setAmoledBlackSubtitle, style: StrumentoText.label.copyWith(color: t.soft)),
                                ],
                              ),
                            ),
                            Switch(value: settings.amoled, onChanged: notifier.setAmoled),
                          ],
                        ),
                      ),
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
        child: Text(text, style: StrumentoText.detail.copyWith(color: StrumentoTokens.of(context).soft)),
      );
}
