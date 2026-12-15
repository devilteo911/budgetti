import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/settings/category_editor_screen.dart';
import 'package:budgetti/features/settings/widgets/manage_page.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a test finds in the grid of categories by.
class CategoryKeys {
  CategoryKeys._();

  /// The + of the head, and the button of the empty screen.
  static const add = Key('categories-add');
  static const addEmpty = Key('categories-add-empty');
  static const restore = Key('categories-restore');
  static Key cell(String id) => ValueKey('category-cell-$id');
}

/// *Categorie*: a grid of icons and names in place of the list, the expenses and
/// the income apart on the segments. No colour is drawn for a category (the icon
/// is in the ink; ADR 0002) and nothing swipes away: a touch opens the editor,
/// where *Elimina* lives. *Ripristina predefiniti* at the foot brings back the
/// defaults that were deleted.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _type = 'expense';

  void _edit([Category? category]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CategoryEditorScreen(category: category, type: _type),
    ),
  );

  Future<void> _restore() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(financeServiceProvider);
    final yes = await showConfirmSheet(
      context,
      title: l10n.setRestoreDefaultsTitle,
      body: l10n.setRestoreCategoriesBody,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.setRestore,
      confirmTone: BarButtonTone.action,
    );
    if (!yes || !mounted) return;
    final revived = await service.restoreDefaultCategories();
    if (!mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        instrumentToast(
          context,
          revived == 0 ? l10n.setNothingToRestore : l10n.setCategoriesRestored,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(categoriesProvider);
    final all = async.value;
    final icons = ref.watch(categoryIconCacheProvider);
    final shown = [
      for (final c in all ?? const <Category>[])
        if (c.type == _type) c,
    ];

    return ManagePage(
      title: l10n.setCategories,
      addLabel: l10n.setNewCategory,
      addKey: CategoryKeys.add,
      onAdd: _edit,
      child: all == null
          ? async.hasError
                ? ManageEmpty(
                    alert: true,
                    text: l10n.setErrorWithDetails(
                      errorText(context, async.error!, async.stackTrace),
                    ),
                  )
                : const SizedBox.shrink()
          : all.isEmpty
          ? ManageEmpty(
              text: l10n.setNoCategories,
              action: BarButton(
                key: CategoryKeys.addEmpty,
                label: l10n.setCreateFirstCategory,
                onPressed: _edit,
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                  sliver: SliverToBoxAdapter(
                    child: InstrumentSegments<String>(
                      options: [
                        (value: 'expense', label: l10n.setExpenses),
                        (value: 'income', label: l10n.setIncome),
                      ],
                      value: _type,
                      onSheet: true,
                      onChanged: (v) => setState(() => _type = v),
                    ),
                  ),
                ),
                // a kind with nothing in it says so, the way out being the plus key
                if (shown.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        l10n.setNoCategories,
                        textAlign: TextAlign.center,
                        style: StrumentoText.detail.copyWith(
                          color: StrumentoTokens.of(context).soft,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 96,
                        ),
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final c = shown[i];
                      return _Cell(
                        key: CategoryKeys.cell(c.id),
                        name: c.name,
                        icon: icons[c.name] ?? Icons.category_outlined,
                        onPressed: () => _edit(c),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    18,
                    18,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: BarButton(
                      key: CategoryKeys.restore,
                      label: l10n.setRestoreDefaults,
                      tone: BarButtonTone.secondary,
                      wide: true,
                      onSheet: true,
                      onPressed: _restore,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// One category: its icon over its name, on a tile of the sheet.
class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.name,
    required this.icon,
    required this.onPressed,
  });

  final String name;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      label: name,
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.97,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            color: t.sheetTile,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: t.ink),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StrumentoText.label.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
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
