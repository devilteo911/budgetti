import 'dart:convert';

import 'package:budgetti/core/constants/category_icons.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/ledger_style.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/settings/widgets/manage_page.dart'
    show newItemColorHex;
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// What a test finds in the category editor by.
class CategoryEditorKeys {
  CategoryEditorKeys._();

  static const name = Key('category-name');
  static const description = Key('category-description');
  static const save = Key('category-save');
  static const delete = Key('category-delete');

  /// The disc of the display: the icon as it will be.
  static const preview = Key('category-preview');
  static Key icon(int codePoint) => ValueKey('category-icon-$codePoint');
}

/// *Modifica categoria* / *Nuova categoria*: a full screen, the cross to leave
/// it. The display is the category as it will be (its icon and its name, the kind
/// over them); below, on the sheet, the name, the kind, an optional description
/// and the icons, grouped and named in the app's language. **No colour to choose**
/// (ADR 0002): a category created here still gets its palette slot from the
/// service, and an existing one keeps the colours it has. It writes by itself;
/// leaving with a change asks first.
class CategoryEditorScreen extends ConsumerStatefulWidget {
  const CategoryEditorScreen({super.key, this.category, this.type = 'expense'});

  final Category? category;

  /// The kind of a new category (the segment the list was on).
  final String type;

  @override
  ConsumerState<CategoryEditorScreen> createState() =>
      _CategoryEditorScreenState();
}

class _CategoryEditorScreenState extends ConsumerState<CategoryEditorScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  late int _icon;
  late String _type;
  bool _saving = false;
  bool _nameMissing = false;

  String get _snapshot =>
      jsonEncode([_name.text, _description.text, _icon, _type]);
  late final String _openedWith;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _name.text = c?.name ?? '';
    _description.text = c?.description ?? '';
    _icon = c?.iconCode ?? categoryIconGroups.first.icons.first.codePoint;
    _type = c?.type ?? widget.type;
    _openedWith = _snapshot;
    // the tile's outline follows the focus
    _nameFocus.addListener(() => setState(() {}));
    _descriptionFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final old = widget.category;
    final note = _description.text.trim();
    final category = Category(
      id: old?.id ?? const Uuid().v4(),
      // the service stamps the owner; an existing row keeps what it has
      userId: old?.userId ?? '',
      name: name,
      iconCode: _icon,
      colorHex: old?.colorHex ?? newItemColorHex,
      colorSlot: old?.colorSlot,
      type: _type,
      description: note.isEmpty ? null : note,
    );
    final service = ref.read(financeServiceProvider);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      if (old == null) {
        await service.addCategory(category);
      } else {
        await service.updateCategory(category);
      }
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(context.l10n.txError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    final c = widget.category!;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final yes = await showConfirmSheet(
      context,
      title: l10n.setDeleteCategoryTitle,
      body: l10n.setDeleteConfirmBody(c.name),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(financeServiceProvider).deleteCategory(c.id);
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(l10n.txError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final typed = _name.text.trim();

    return DiscardGuard(
      isDirty: () => _snapshot != _openedWith,
      child: Scaffold(
        backgroundColor: t.body,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              InstrumentHeader(
                title: widget.category == null
                    ? l10n.setNewCategory
                    : l10n.setEditCategory,
                close: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: InstrumentDisplay(
                  label: _type == 'income'
                      ? l10n.commonIncome
                      : l10n.commonExpense,
                  figure: typed.isEmpty ? l10n.setNewCategory : typed,
                  figureStyle: StrumentoText.figureSheet.copyWith(
                    fontSize: 31,
                    letterSpacing: -0.6,
                  ),
                  lead: DecoratedBox(
                    key: CategoryEditorKeys.preview,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.keyFace,
                    ),
                    child: SizedBox.square(
                      dimension: 62,
                      child: Icon(
                        // the name stands in for an icon code the picker does not know, as the
                        // list does
                        categoryIcon(
                          widget.category?.name ?? '',
                          iconCode: _icon,
                        ),
                        size: 28,
                        color: t.onKey,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.sheet,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DescriptionTile(
                                fieldKey: CategoryEditorKeys.name,
                                controller: _name,
                                focus: _nameFocus,
                                label: l10n.setFieldName,
                                error: _nameMissing ? l10n.setErrName : null,
                                height: 66,
                                onSheet: true,
                                onChanged: (_) => setState(() {
                                  _nameMissing = false;
                                }),
                              ),
                              const SizedBox(height: 8),
                              InstrumentSegments<String>(
                                options: [
                                  (value: 'expense', label: l10n.commonExpense),
                                  (value: 'income', label: l10n.commonIncome),
                                ],
                                value: _type,
                                onSheet: true,
                                onChanged: (v) => setState(() => _type = v),
                              ),
                              const SizedBox(height: 8),
                              DescriptionTile(
                                fieldKey: CategoryEditorKeys.description,
                                controller: _description,
                                focus: _descriptionFocus,
                                label: l10n.setFieldDescription,
                                height: 66,
                                onSheet: true,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                l10n.setFieldIcon,
                                style: StrumentoText.label.copyWith(
                                  color: t.soft,
                                  height: 1.3,
                                ),
                              ),
                              for (final group in categoryIconGroups) ...[
                                const SizedBox(height: 12),
                                Text(
                                  group.label(l10n),
                                  style: StrumentoText.label.copyWith(
                                    color: t.soft,
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _IconGrid(
                                  icons: group.icons,
                                  selected: _icon,
                                  onPick: (code) =>
                                      setState(() => _icon = code),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          18,
                          4,
                          18,
                          16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Row(
                          children: [
                            if (widget.category != null) ...[
                              Expanded(
                                child: BarButton(
                                  key: CategoryEditorKeys.delete,
                                  label: l10n.commonDelete,
                                  tone: BarButtonTone.irreversible,
                                  wide: true,
                                  onPressed: _saving ? null : _delete,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              flex: 2,
                              child: BarButton(
                                key: CategoryEditorKeys.save,
                                label: l10n.setSaveCategory,
                                wide: true,
                                onPressed: _saving ? null : _save,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A group of icons, six to a row, the chosen one on the inverse face. No colour:
/// the picture is all that tells them apart.
class _IconGrid extends StatelessWidget {
  const _IconGrid({
    required this.icons,
    required this.selected,
    required this.onPick,
  });

  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 6.0;
        final cell = (box.maxWidth - gap * 5) / 6;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final icon in icons)
              SizedBox.square(
                dimension: cell,
                child: Semantics(
                  button: true,
                  selected: icon.codePoint == selected,
                  onTap: () => onPick(icon.codePoint),
                  excludeSemantics: true,
                  // ponytail: an icon has no name to read out, only whether it is
                  // the chosen one
                  child: Pressable(
                    key: CategoryEditorKeys.icon(icon.codePoint),
                    onPressed: () => onPick(icon.codePoint),
                    pressedScale: 0.94,
                    builder: (context, pressed) => DecoratedBox(
                      decoration: BoxDecoration(
                        color: icon.codePoint == selected
                            ? t.inverseFace
                            : t.sheetTile,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: icon.codePoint == selected
                            ? t.inverseText
                            : t.ink,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
