import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/finance_math.dart' show Receivable;
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/movimenti_rules.dart' show DayKind, dayKind;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/dials.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/features/transactions/widgets/receivable_badge.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// What takes the keypad's place when a field is touched: a grey panel of the
/// keypad's width, tall enough for three rows of categories. Its cells are the
/// body's colour, and the chosen one is the inverse face.
class AddPanel extends StatelessWidget {
  const AddPanel({super.key, required this.child});

  static const height = 300.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: StrumentoTokens.of(context).tile,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    ),
  );
}

/// One cell of a panel: [chosen] turns it to the inverse face.
class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.label,
    required this.chosen,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final bool chosen;
  final VoidCallback onPressed;
  final Widget Function(Color ink) child;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: chosen,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.97,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: chosen ? t.inverseFace : t.body,
            borderRadius: BorderRadius.circular(20),
          ),
          child: child(chosen ? t.inverseText : t.ink),
        ),
      ),
    );
  }
}

/// The categories of the kind being typed, four to a row.
class CategoryPanel extends StatelessWidget {
  const CategoryPanel({
    super.key,
    required this.categories,
    required this.icons,
    required this.selected,
    required this.onPicked,
  });

  /// A category's cell in tests.
  static Key cellKey(String name) => ValueKey('category-cell-$name');

  final List<Category> categories;
  final Map<String, IconData> icons;
  final String? selected;
  final ValueChanged<Category> onPicked;

  @override
  Widget build(BuildContext context) => AddPanel(
    child: GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 9,
      crossAxisSpacing: 8,
      childAspectRatio: 80 / 87,
      padding: const EdgeInsets.all(10),
      children: [
        for (final c in categories)
          KeyedSubtree(
            key: cellKey(c.name),
            child: _Cell(
              label: c.name,
              chosen: c.name == selected,
              onPressed: () => onPicked(c),
              child: (ink) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icons[c.name] ?? Icons.category_outlined,
                      size: 22,
                      color: ink,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.label.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The owner's tags, four to a row like the categories. More than one can be on,
/// so a touch does not close it: "Fatto" does.
class TagPanel extends StatelessWidget {
  const TagPanel({
    super.key,
    required this.tags,
    required this.selected,
    required this.onToggle,
    required this.onDone,
  });

  /// A tag's cell in tests.
  static Key cellKey(String name) => ValueKey('tag-cell-$name');
  static const doneKey = Key('tag-panel-done');

  final List<String> tags;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => AddPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 48,
            ),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            itemCount: tags.length,
            itemBuilder: (context, i) => KeyedSubtree(
              key: cellKey(tags[i]),
              child: _Cell(
                label: tags[i],
                chosen: selected.contains(tags[i]),
                onPressed: () => onToggle(tags[i]),
                child: (ink) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      tags[i],
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.label.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: SizedBox(
            width: 76,
            height: 50,
            child: _PanelButton(
              key: doneKey,
              label: context.l10n.addDone,
              dark: true,
              onPressed: onDone,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The accounts, one to a row, with what each holds.
class AccountPanel extends StatelessWidget {
  const AccountPanel({
    super.key,
    required this.accounts,
    required this.selectedId,
    required this.currency,
    required this.onPicked,
  });

  /// An account's row in tests.
  static Key rowKey(String id) => ValueKey('account-row-$id');

  final List<Account> accounts;
  final String? selectedId;
  final NumberFormat currency;
  final ValueChanged<Account> onPicked;

  @override
  Widget build(BuildContext context) => AddPanel(
    child: ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: accounts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final a = accounts[i];
        return SizedBox(
          key: rowKey(a.id),
          height: 56,
          child: _Cell(
            label: '${a.name}, ${currency.format(a.balance)}',
            chosen: a.id == selectedId,
            onPressed: () => onPicked(a),
            child: (ink) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      a.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.value.copyWith(color: ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    currency.format(a.balance),
                    style: StrumentoText.detail.copyWith(
                      color: ink.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// A button of a panel ("Oggi", "Fatto"): a cell of the panel's own colour, or
/// with [dark] the inverse face (a dark key on the light theme, a light one on
/// the dark: the switch's chosen segment does the same).
class _PanelButton extends StatelessWidget {
  const _PanelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.dark = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.97,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? t.inverseFace : t.body,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: StrumentoText.value.copyWith(
                fontWeight: FontWeight.w600,
                color: dark ? t.inverseText : t.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The day: the jog wheel, "Oggi" to snap back to today and "Fatto" to give the
/// keypad its place again.
class DatePanel extends StatelessWidget {
  const DatePanel({
    super.key,
    required this.date,
    required this.now,
    required this.first,
    required this.locale,
    required this.onChanged,
    required this.onDone,
  });

  static const todayKey = Key('date-panel-today');
  static const doneKey = Key('date-panel-done');

  final DateTime date;
  final DateTime now;
  final DateTime first;
  final String locale;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AddPanel(
      child: Stack(
        children: [
          Positioned.fill(
            child: JogWheel(
              date: date,
              first: first,
              last: now,
              semanticLabel: l10n.commonDate,
              // "Oggi", "Ieri", else the weekday: the date itself is under it.
              title: switch (dayKind(date, now)) {
                DayKind.today => l10n.movToday,
                DayKind.yesterday => l10n.movYesterday,
                DayKind.other => toBeginningOfSentenceCase(
                  DateFormat('EEEE', locale).format(date),
                )!,
              },
              subtitle: DateFormat(
                date.year == now.year ? 'd MMMM' : 'd MMMM y',
                locale,
              ).format(date),
              labelOf: (d) => DateUtils.isSameDay(d, now)
                  ? l10n.movToday.toLowerCase()
                  : DateFormat('EEE d', locale).format(d),
              onChanged: onChanged,
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            width: 76,
            height: 50,
            child: _PanelButton(
              key: todayKey,
              label: l10n.movToday,
              onPressed: () => onChanged(now),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            width: 76,
            height: 50,
            child: _PanelButton(
              key: doneKey,
              label: l10n.addDone,
              dark: true,
              onPressed: onDone,
            ),
          ),
        ],
      ),
    );
  }
}

/// "In quanti": the notched knob, "di cui offro" beside it with its stepper, "Ho
/// anticipato tutto" and "Fatto". Which people count and how many are offered is
/// the owner's choice; what the others owe is [othersShareOf]'s (the screen's).
class SplitPanel extends StatelessWidget {
  const SplitPanel({
    super.key,
    required this.people,
    required this.offered,
    required this.all,
    required this.onPeople,
    required this.onOffered,
    required this.onAll,
    required this.onDone,
  });

  static const offeredKey = Key('split-offered');
  static const lessKey = Key('split-offered-less');
  static const moreKey = Key('split-offered-more');
  static const allKey = Key('split-all');
  static const doneKey = Key('split-done');

  final int people;
  final int offered;
  final bool all;
  final ValueChanged<int> onPeople;
  final ValueChanged<int> onOffered;
  final VoidCallback onAll;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = StrumentoTokens.of(context);
    return AddPanel(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 2, 0, 0),
                    child: Text(
                      l10n.addHowMany,
                      style: StrumentoText.label.copyWith(color: t.soft),
                    ),
                  ),
                  Expanded(
                    child: NotchKnob(
                      count: people,
                      onChanged: onPeople,
                      unitOf: l10n.addPeople,
                      semanticLabel: l10n.addHowMany,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 112,
              child: Column(
                children: [
                  Expanded(
                    child: DecoratedBox(
                      key: offeredKey,
                      decoration: BoxDecoration(
                        color: t.body,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.addOffered,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _Step(
                                key: lessKey,
                                icon: Icons.remove,
                                label: l10n.addOfferedLess,
                                onPressed: offered > 0 && !all
                                    ? () => onOffered(offered - 1)
                                    : null,
                              ),
                              SizedBox(
                                width: 26,
                                child: Text(
                                  all ? '–' : '$offered',
                                  textAlign: TextAlign.center,
                                  style: StrumentoText.value.copyWith(
                                    fontSize: 20,
                                    color: t.ink,
                                  ),
                                ),
                              ),
                              _Step(
                                key: moreKey,
                                icon: Icons.add,
                                label: l10n.addOfferedMore,
                                onPressed: offered < people - 1 && !all
                                    ? () => onOffered(offered + 1)
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    height: 65,
                    child: _Cell(
                      key: allKey,
                      label: l10n.addAllAdvanced,
                      chosen: all,
                      onPressed: onAll,
                      child: (ink) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Center(
                          child: Text(
                            l10n.addAllAdvanced,
                            textAlign: TextAlign.center,
                            style: StrumentoText.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 50,
                    child: _PanelButton(
                      key: doneKey,
                      label: l10n.addDone,
                      dark: true,
                      onPressed: onDone,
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

/// One of the round − and + of "di cui offro".
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.35 : 1,
        child: Pressable(
          onPressed: onPressed,
          pressedScale: 0.92,
          builder: (context, pressed) => DecoratedBox(
            decoration: BoxDecoration(color: t.tile, shape: BoxShape.circle),
            child: SizedBox(
              width: 30,
              height: 30,
              child: Icon(icon, size: 16, color: t.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// The shared expenses an income may pay back, newest first: "not a
/// reimbursement" at the top (also the way to drop a link), then one row each
/// with its day and what is still owed on it.
class ReimbursePanel extends StatelessWidget {
  const ReimbursePanel({
    super.key,
    required this.expenses,
    required this.receivables,
    required this.currency,
    required this.locale,
    required this.selectedId,
    required this.onPicked,
  });

  static const noneKey = Key('reimburse-none');

  /// An expense's row in tests.
  static Key rowKey(String id) => ValueKey('reimburse-row-$id');

  final List<Transaction> expenses;
  final Map<String, Receivable>? receivables;
  final NumberFormat currency;
  final String locale;
  final String? selectedId;

  /// The expense picked, or null for "not a reimbursement".
  final ValueChanged<Transaction?> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AddPanel(
      child: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SizedBox(
            key: noneKey,
            height: 56,
            child: _Cell(
              label: l10n.txNotAReimbursement,
              chosen: selectedId == null,
              onPressed: () => onPicked(null),
              child: (ink) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.txNotAReimbursement,
                    style: StrumentoText.value.copyWith(color: ink),
                  ),
                ),
              ),
            ),
          ),
          for (final e in expenses) ...[
            const SizedBox(height: 8),
            SizedBox(
              key: rowKey(e.id),
              height: 56,
              child: _Cell(
                label: reimburseTitle(e),
                chosen: e.id == selectedId,
                onPressed: () => onPicked(e),
                child: (ink) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          reimburseTitle(e),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: StrumentoText.value.copyWith(color: ink),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        [
                          DateFormat('d MMM', locale).format(e.date),
                          if (receivables?[e.id] case final r?)
                            receivableBadgeShort(l10n, currency, r),
                        ].join(' · '),
                        style: StrumentoText.detail.copyWith(
                          color: ink.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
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

/// How an expense reads where it is picked: its description, else its category.
String reimburseTitle(Transaction t) =>
    t.description.trim().isEmpty ? t.category : t.description;
