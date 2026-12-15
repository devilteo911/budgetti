import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:flutter/material.dart';

/// Language: System / Italiano / English.
class LanguageSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const LanguageSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => InstrumentSegments<String>(
        options: [
          (value: 'system', label: context.l10n.commonSystem),
          (value: 'it', label: 'Italiano'),
          (value: 'en', label: 'English'),
        ],
        value: value,
        onChanged: onChanged,
      );
}

/// Brightness: System / Light / Dark.
class ThemeModeSelector extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;
  const ThemeModeSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => InstrumentSegments<ThemeMode>(
        options: [
          (value: ThemeMode.system, label: context.l10n.commonSystem),
          (value: ThemeMode.light, label: context.l10n.setThemeLight),
          (value: ThemeMode.dark, label: context.l10n.setThemeDark),
        ],
        value: value,
        onChanged: onChanged,
      );
}
