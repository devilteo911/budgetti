import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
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
