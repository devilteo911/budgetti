import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/models/period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The filters of Movimenti, in a sheet: the period, the categories, the tags.
/// Each chip applies at once, and the button at the bottom says how many
/// movements the list now holds: the very query the list runs.
/// [now] pins "today" for a test; the clock when null.
class MovimentiFilterSheet extends ConsumerWidget {
  const MovimentiFilterSheet({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final today = now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final filters = ref.watch(transactionFiltersProvider);
    final notifier = ref.read(transactionFiltersProvider.notifier);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final tags = ref.watch(tagsProvider).value ?? const [];
    final count = ref.watch(filteredTotalsProvider).value?.count;

    final range = filters.dateRange;
    final current = range == null ? null : (start: range.start, end: range.end);
    final preset = presetOf(current, today);

    void setPreset(PeriodPreset p) {
      final r = p.range(today);
      notifier.setDateRange(
        r == null ? null : DateTimeRange(start: r.start, end: r.end),
      );
    }

    Future<void> pickDates() async {
      final bounds = pickerBounds(current, today);
      final picked = await showDateRangePicker(
        context: context,
        initialDateRange: bounds.initial == null
            ? null
            : DateTimeRange(
                start: bounds.initial!.start,
                end: bounds.initial!.end,
              ),
        firstDate: bounds.first,
        lastDate: bounds.last,
      );
      if (picked != null) notifier.setDateRange(picked);
    }

    final presets = {
      PeriodPreset.thisMonth: l10n.movPresetThisMonth,
      PeriodPreset.last7: l10n.movPresetLast7,
      PeriodPreset.last30: l10n.movPresetLast30,
      PeriodPreset.thisYear: l10n.movPresetThisYear,
      PeriodPreset.all: l10n.txAllTime,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 7, 22, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.txFilters,
                  style: StrumentoText.name.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Semantics(
                button: true,
                child: InkWell(
                  onTap: () => notifier.reset(today),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Align(
                      widthFactor: 1,
                      child: Text(
                        l10n.txResetAll,
                        style: StrumentoText.detail.copyWith(color: t.soft),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Label(l10n.txDateRange, first: true),
                _Chips([
                  for (final e in presets.entries)
                    FilterPill(
                      label: e.value,
                      selected: preset == e.key,
                      onTap: () => setPreset(e.key),
                    ),
                  FilterPill(
                    label: preset == null && range != null
                        ? rangeLabel(locale, range.start, range.end)
                        : l10n.movPresetPick,
                    selected: preset == null,
                    onTap: pickDates,
                  ),
                ]),
                if (categories.isNotEmpty) ...[
                  _Label(l10n.txCategories),
                  _Chips([
                    for (final c in categories)
                      FilterPill(
                        label: c.name,
                        selected: filters.categories.contains(c.name),
                        onTap: () => notifier.toggleCategory(c.name),
                      ),
                  ]),
                ],
                if (tags.isNotEmpty) ...[
                  _Label(l10n.commonTags),
                  _Chips([
                    for (final tag in tags)
                      FilterPill(
                        label: tag.name,
                        selected: filters.tags.contains(tag.name),
                        onTap: () => notifier.toggleTag(tag.name),
                      ),
                  ]),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(22, 20, 22, sheetBottomPadding(context)),
          child: count == null
              ? const BarButton(label: '', wide: true, busy: true)
              : BarButton(
                  label: l10n.movShowCount(count),
                  wide: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.first = false});

  final String text;

  /// The first one sits under the title row, which already has its air.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 4 : 15, bottom: 7),
    child: Text(
      text,
      style: StrumentoText.label.copyWith(
        color: StrumentoTokens.of(context).soft,
      ),
    ),
  );
}

class _Chips extends StatelessWidget {
  const _Chips(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);
}

/// A pill that is on or off. On is the ink face with the body's colour as text,
/// which holds in both themes. It never carries a category's or a tag's colour.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: Pressable(
        onPressed: onTap,
        pressedScale: 0.96,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? t.inverseFace : t.sheetTile,
            borderRadius: BorderRadius.circular(18),
          ),
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: StrumentoText.label.copyWith(
                    color: selected ? t.inverseText : t.ink,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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
